/**
 * Valhalla Routing Engine Wrapper
 * 
 * Uses the free public FOSSGIS Valhalla instance for route calculation.
 * No API key required.
 * 
 * Valhalla is the open-source routing engine used by Tesla, Mapbox, and others.
 * Docs: https://valhalla.github.io/valhalla/api/turn-by-turn/api-reference/
 */

const VALHALLA_BASE_URL = process.env.VALHALLA_URL || 'https://valhalla1.openstreetmap.de';

/**
 * Get a driving route between two points.
 * @param {{ lat: number, lng: number }} start
 * @param {{ lat: number, lng: number }} end
 * @returns {{ distance_m: number, duration_s: number, geometry: object }}
 */
async function getRoute(start, end) {
    const body = {
        locations: [
            { lat: start.lat, lon: start.lng, type: 'break' },
            { lat: end.lat, lon: end.lng, type: 'break' },
        ],
        costing: 'auto',
        directions_options: { units: 'kilometers' },
    };

    const response = await fetch(`${VALHALLA_BASE_URL}/route`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
    });

    if (!response.ok) {
        const errorBody = await response.text();
        throw new Error(`Valhalla API error (${response.status}): ${errorBody}`);
    }

    const data = await response.json();
    const trip = data.trip;

    if (!trip || !trip.legs || trip.legs.length === 0) {
        throw new Error('No route found between the given coordinates');
    }

    // Decode the shape (Valhalla uses encoded polyline with 6 decimal precision)
    const leg = trip.legs[0];
    const geometry = decodePolyline(leg.shape, 6);

    return {
        distance_m: trip.summary.length * 1000, // Valhalla returns km with 'kilometers' unit
        duration_s: trip.summary.time,
        geometry: {
            type: 'LineString',
            coordinates: geometry, // [lng, lat] pairs for GeoJSON compatibility
        },
        steps: leg.maneuvers || [],
    };
}

/**
 * Get a driving route through multiple waypoints.
 * @param {{ lat: number, lng: number }} start
 * @param {{ lat: number, lng: number }[]} waypoints - intermediate stops
 * @param {{ lat: number, lng: number }} end
 * @returns {{ distance_m: number, duration_s: number, geometry: object, legs: object[] }}
 */
async function getRouteWithWaypoints(start, waypoints, end) {
    const allPoints = [start, ...waypoints, end];
    const locations = allPoints.map(p => ({
        lat: p.lat,
        lon: p.lng,
        type: 'break',
    }));

    const body = {
        locations,
        costing: 'auto',
        directions_options: { units: 'kilometers' },
    };

    const response = await fetch(`${VALHALLA_BASE_URL}/route`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
    });

    if (!response.ok) {
        const errorBody = await response.text();
        throw new Error(`Valhalla API error (${response.status}): ${errorBody}`);
    }

    const data = await response.json();
    const trip = data.trip;

    if (!trip || !trip.legs || trip.legs.length === 0) {
        throw new Error('No route found through the given waypoints');
    }

    // Combine all leg shapes into one geometry
    const allCoords = [];
    for (const leg of trip.legs) {
        const coords = decodePolyline(leg.shape, 6);
        allCoords.push(...coords);
    }

    return {
        distance_m: trip.summary.length * 1000,
        duration_s: trip.summary.time,
        geometry: {
            type: 'LineString',
            coordinates: allCoords,
        },
        legs: trip.legs,
    };
}

/**
 * Decode an encoded polyline string into an array of [lng, lat] coordinates.
 * Valhalla uses 6 decimal precision (unlike Google's 5).
 * @param {string} encoded - The encoded polyline string
 * @param {number} precision - Decimal precision (6 for Valhalla)
 * @returns {number[][]} Array of [lng, lat] coordinate pairs
 */
function decodePolyline(encoded, precision = 6) {
    const factor = Math.pow(10, precision);
    const coordinates = [];
    let lat = 0;
    let lng = 0;
    let index = 0;

    while (index < encoded.length) {
        let shift = 0;
        let result = 0;
        let byte;

        do {
            byte = encoded.charCodeAt(index++) - 63;
            result |= (byte & 0x1f) << shift;
            shift += 5;
        } while (byte >= 0x20);

        const dlat = (result & 1) ? ~(result >> 1) : (result >> 1);
        lat += dlat;

        shift = 0;
        result = 0;

        do {
            byte = encoded.charCodeAt(index++) - 63;
            result |= (byte & 0x1f) << shift;
            shift += 5;
        } while (byte >= 0x20);

        const dlng = (result & 1) ? ~(result >> 1) : (result >> 1);
        lng += dlng;

        coordinates.push([lng / factor, lat / factor]); // GeoJSON: [lng, lat]
    }

    return coordinates;
}

/**
 * Get a point along a GeoJSON LineString at a specific fraction of total distance.
 * @param {object} geometry - GeoJSON LineString geometry
 * @param {number} fraction - 0.0 to 1.0
 * @returns {{ lat: number, lng: number }}
 */
function getPointAlongRoute(geometry, fraction) {
    const coords = geometry.coordinates;
    if (coords.length === 0) return null;
    if (fraction <= 0) return { lng: coords[0][0], lat: coords[0][1] };
    if (fraction >= 1) return { lng: coords[coords.length - 1][0], lat: coords[coords.length - 1][1] };

    let totalDist = 0;
    const segDists = [];
    for (let i = 1; i < coords.length; i++) {
        const d = haversineDistance(
            coords[i - 1][1], coords[i - 1][0],
            coords[i][1], coords[i][0]
        );
        segDists.push(d);
        totalDist += d;
    }

    const targetDist = totalDist * fraction;
    let accumulated = 0;

    for (let i = 0; i < segDists.length; i++) {
        if (accumulated + segDists[i] >= targetDist) {
            const segFraction = (targetDist - accumulated) / segDists[i];
            const lng = coords[i][0] + (coords[i + 1][0] - coords[i][0]) * segFraction;
            const lat = coords[i][1] + (coords[i + 1][1] - coords[i][1]) * segFraction;
            return { lat, lng };
        }
        accumulated += segDists[i];
    }

    return { lng: coords[coords.length - 1][0], lat: coords[coords.length - 1][1] };
}

/**
 * Haversine distance between two points in meters.
 */
function haversineDistance(lat1, lon1, lat2, lon2) {
    const R = 6371000;
    const toRad = (d) => d * Math.PI / 180;
    const dLat = toRad(lat2 - lat1);
    const dLon = toRad(lon2 - lon1);
    const a = Math.sin(dLat / 2) ** 2 +
        Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLon / 2) ** 2;
    return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

module.exports = { getRoute, getRouteWithWaypoints, getPointAlongRoute, haversineDistance };
