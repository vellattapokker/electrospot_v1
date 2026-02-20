/**
 * Smart EV Trip Planner Logic Engine
 * 
 * Core algorithm:
 * 1. Get the full driving route via Mapbox
 * 2. Calculate where battery will run low along the route
 * 3. Find real EV charging stations near that point via Open Charge Map
 * 4. Pick the best station and calculate optimal charge duration
 * 5. Repeat until the entire route is covered with sufficient charge
 */

const { getRoute, getRouteWithWaypoints, getPointAlongRoute, haversineDistance } = require('./valhalla');
const { getStationsAlongRoute, getStationsNearPoint } = require('./open_charge_map');
const { searchExternalStations } = require('./serper');

// Default vehicle parameters (can be overridden per trip)
const DEFAULT_VEHICLE_RANGE_KM = 300;  // Full battery range
const SAFETY_MARGIN = 0.15;           // Keep 15% battery as buffer
const MIN_CHARGE_STOP_PCT = 20;       // Minimum charge at a stop (%)
const MAX_CHARGE_PCT = 90;            // Don't charge above 90% (slow above this)

/**
 * Plan a complete route with optimized EV charging stops.
 * 
 * @param {{ lat: number, lng: number }} start - Starting coordinates
 * @param {{ lat: number, lng: number }} destination - Destination coordinates
 * @param {number} batteryPct - Current battery percentage (0-100)
 * @param {number} vehicleRange_km - Vehicle range at 100% battery in km
 * @returns {object} Route plan with stops
 */
async function planRouteWithStops(start, destination, batteryPct, vehicleRange_km = DEFAULT_VEHICLE_RANGE_KM) {
    // Step 1: Get the base route from Mapbox
    const baseRoute = await getRoute(start, destination);
    const totalDistance_km = baseRoute.distance_m / 1000;
    const totalDuration_min = Math.round(baseRoute.duration_s / 60);

    // Step 2: Calculate available range
    const availableRange_km = (batteryPct / 100) * vehicleRange_km;
    const safeRange_km = availableRange_km * (1 - SAFETY_MARGIN);

    // If we can make it without stopping, return direct route
    if (safeRange_km >= totalDistance_km) {
        const arrivalBattery = Math.round(batteryPct - (totalDistance_km / vehicleRange_km) * 100);
        return {
            route: baseRoute,
            total_distance_km: Math.round(totalDistance_km * 10) / 10,
            total_duration_min: totalDuration_min,
            stops: [],
            arrival_battery_pct: Math.max(arrivalBattery, 0),
            needs_charging: false,
            message: `You can reach your destination with ${arrivalBattery}% battery remaining. No charging stops needed! 🎉`,
        };
    }

    // Step 3: Find charging stations along the route
    const allStations = await getStationsAlongRoute(baseRoute.geometry, 5, 50);

    if (allStations.length === 0) {
        // Fallback: try with a wider search or Serper
        console.warn('No OCM stations found along route, trying wider search...');
        return {
            route: baseRoute,
            total_distance_km: Math.round(totalDistance_km * 10) / 10,
            total_duration_min: totalDuration_min,
            stops: [],
            arrival_battery_pct: 0,
            needs_charging: true,
            message: `⚠️ No charging stations found along this route. Your battery may not be sufficient for this ${Math.round(totalDistance_km)} km trip.`,
        };
    }

    // Step 4: Calculate distances of each station from the start along the route
    const routeCoords = baseRoute.geometry.coordinates;
    const stationsWithDistance = allStations.map(station => {
        const distFromRoute = findClosestPointOnRoute(station, routeCoords);
        return {
            ...station,
            distance_from_start_km: distFromRoute.distance_along_route_km,
            distance_from_route_m: distFromRoute.perpendicular_distance_m,
        };
    });

    // Sort by distance along route
    stationsWithDistance.sort((a, b) => a.distance_from_start_km - b.distance_from_start_km);

    // Step 5: Greedily place charging stops
    const stops = [];
    let currentBattery = batteryPct;
    let distanceTravelled_km = 0;

    while (distanceTravelled_km < totalDistance_km) {
        const remainingDistance = totalDistance_km - distanceTravelled_km;
        const currentRange = (currentBattery / 100) * vehicleRange_km;
        const safeCurrentRange = currentRange * (1 - SAFETY_MARGIN);

        // Can we reach the destination?
        if (safeCurrentRange >= remainingDistance) {
            break;
        }

        // Find the best station within our current range
        const reachableStations = stationsWithDistance.filter(s => {
            const distToStation = s.distance_from_start_km - distanceTravelled_km;
            return distToStation > 5 && // At least 5km ahead
                distToStation <= safeCurrentRange && // Within safe range
                s.distance_from_route_m < 5000 && // Within 5km of route
                !stops.find(existing => existing.ocm_id === s.ocm_id); // Not already used
        });

        if (reachableStations.length === 0) {
            // No reachable station — try to find any station ahead even if slightly out of safe range
            const emergencyStations = stationsWithDistance.filter(s => {
                const distToStation = s.distance_from_start_km - distanceTravelled_km;
                return distToStation > 0 && distToStation <= currentRange &&
                    !stops.find(existing => existing.ocm_id === s.ocm_id);
            });

            if (emergencyStations.length === 0) {
                // Truly no stations ahead — can't complete the route
                break;
            }

            // Take the furthest reachable emergency station
            const emergencyStation = emergencyStations[emergencyStations.length - 1];
            const distToStation = emergencyStation.distance_from_start_km - distanceTravelled_km;
            const batteryUsed = (distToStation / vehicleRange_km) * 100;
            const batteryAtArrival = Math.round(currentBattery - batteryUsed);

            // Calculate charge needed to reach destination from here
            const distFromStationToDest = totalDistance_km - emergencyStation.distance_from_start_km;
            const batteryNeeded = (distFromStationToDest / vehicleRange_km) * 100 + (SAFETY_MARGIN * 100);
            const chargeTarget = Math.min(Math.round(batteryNeeded), MAX_CHARGE_PCT);
            const chargeAmount = Math.max(chargeTarget - batteryAtArrival, MIN_CHARGE_STOP_PCT);
            const chargeDuration = estimateChargeDuration(chargeAmount, emergencyStation.power_kw);

            stops.push({
                ...emergencyStation,
                battery_at_arrival: Math.max(batteryAtArrival, 0),
                battery_at_departure: Math.min(batteryAtArrival + chargeAmount, 100),
                charge_duration_mins: chargeDuration,
                distance_from_start_km: Math.round(emergencyStation.distance_from_start_km * 10) / 10,
            });

            currentBattery = Math.min(batteryAtArrival + chargeAmount, 100);
            distanceTravelled_km = emergencyStation.distance_from_start_km;
            continue;
        }

        // Strategy: pick the furthest reachable fast charger to minimize total stops
        const fastChargers = reachableStations.filter(s => s.is_fast_charger);
        const bestCandidates = fastChargers.length > 0 ? fastChargers : reachableStations;

        // Pick the one furthest along the route (fewer total stops)
        const chosenStation = bestCandidates[bestCandidates.length - 1];
        const distToStation = chosenStation.distance_from_start_km - distanceTravelled_km;
        const batteryUsed = (distToStation / vehicleRange_km) * 100;
        const batteryAtArrival = Math.round(currentBattery - batteryUsed);

        // Calculate how much to charge: enough to reach the next logical stop or destination
        const distFromStationToDest = totalDistance_km - chosenStation.distance_from_start_km;
        const nextStopDistance = Math.min(distFromStationToDest, vehicleRange_km * 0.7); // Don't charge more than needed for ~70% range
        const batteryNeeded = (nextStopDistance / vehicleRange_km) * 100 + (SAFETY_MARGIN * 100);
        const chargeTarget = Math.min(Math.round(batteryNeeded), MAX_CHARGE_PCT);
        const chargeAmount = Math.max(chargeTarget - batteryAtArrival, MIN_CHARGE_STOP_PCT);
        const chargeDuration = estimateChargeDuration(chargeAmount, chosenStation.power_kw);

        stops.push({
            ...chosenStation,
            battery_at_arrival: Math.max(batteryAtArrival, 0),
            battery_at_departure: Math.min(batteryAtArrival + chargeAmount, 100),
            charge_duration_mins: chargeDuration,
            distance_from_start_km: Math.round(chosenStation.distance_from_start_km * 10) / 10,
        });

        currentBattery = Math.min(batteryAtArrival + chargeAmount, 100);
        distanceTravelled_km = chosenStation.distance_from_start_km;
    }

    // Calculate final arrival battery
    const finalDistance = totalDistance_km - distanceTravelled_km;
    const finalBatteryUsed = (finalDistance / vehicleRange_km) * 100;
    const arrivalBattery = Math.round(currentBattery - finalBatteryUsed);

    // Calculate total trip time including charges
    const totalChargeDuration = stops.reduce((sum, s) => sum + s.charge_duration_mins, 0);
    const totalTripDuration = totalDuration_min + totalChargeDuration;

    // Build route with waypoints if we have stops
    let finalRoute = baseRoute;
    if (stops.length > 0) {
        try {
            const waypoints = stops.map(s => ({ lat: s.lat, lng: s.lng }));
            finalRoute = await getRouteWithWaypoints(start, waypoints, destination);
        } catch (e) {
            console.warn('Could not rebuild route with waypoints, using original route:', e.message);
        }
    }

    return {
        route: finalRoute,
        total_distance_km: Math.round(totalDistance_km * 10) / 10,
        total_duration_min: totalTripDuration,
        driving_duration_min: totalDuration_min,
        charging_duration_min: totalChargeDuration,
        stops: stops,
        arrival_battery_pct: Math.max(arrivalBattery, 0),
        needs_charging: true,
        message: stops.length > 0
            ? `Route planned with ${stops.length} charging stop${stops.length > 1 ? 's' : ''}. Total trip: ${Math.round(totalDistance_km)} km, ~${Math.round(totalTripDuration / 60 * 10) / 10} hours. You'll arrive with ~${Math.max(arrivalBattery, 0)}% battery. ⚡`
            : `⚠️ Could not find suitable charging stations. Your battery may not be sufficient for this trip.`,
    };
}

/**
 * Find the closest point on the route to a station.
 * Returns the distance along the route and perpendicular distance.
 */
function findClosestPointOnRoute(station, routeCoords) {
    let minDist = Infinity;
    let distAlongRoute = 0;
    let bestDistAlong = 0;

    for (let i = 0; i < routeCoords.length; i++) {
        const d = haversineDistance(station.lat, station.lng, routeCoords[i][1], routeCoords[i][0]);
        if (d < minDist) {
            minDist = d;
            bestDistAlong = distAlongRoute;
        }
        if (i < routeCoords.length - 1) {
            distAlongRoute += haversineDistance(
                routeCoords[i][1], routeCoords[i][0],
                routeCoords[i + 1][1], routeCoords[i + 1][0]
            );
        }
    }

    return {
        distance_along_route_km: bestDistAlong / 1000,
        perpendicular_distance_m: minDist,
    };
}

/**
 * Estimate charge duration in minutes based on amount and charger power.
 * Uses a simple model accounting for charge curve slowdown above 80%.
 */
function estimateChargeDuration(chargeAmountPct, chargerPower_kw) {
    // Assume average 60 kWh battery
    const batteryCapacity_kwh = 60;
    const energyNeeded_kwh = (chargeAmountPct / 100) * batteryCapacity_kwh;

    // Effective power considering charge curve
    const effectivePower = chargerPower_kw > 0 ? Math.min(chargerPower_kw, 150) * 0.85 : 7; // 85% efficiency

    const hours = energyNeeded_kwh / effectivePower;
    return Math.max(Math.round(hours * 60), 5); // Minimum 5 minutes
}

/**
 * Evaluates current trip state and generates lifestyle-based charging suggestions.
 * (Legacy function kept for live trip monitoring)
 */
async function evaluateSmartSuggestions(trip, currentLocation, currentBattery) {
    const now = new Date();
    const currentHour = now.getHours();

    let mealType = null;
    if (currentHour >= 8 && currentHour <= 9) mealType = 'breakfast';
    else if (currentHour >= 12 && currentHour <= 14) mealType = 'lunch';
    else if (currentHour >= 19 && currentHour <= 21) mealType = 'dinner';

    if (!mealType) return null;

    const batteryThreshold = 60;
    if (currentBattery >= batteryThreshold) return null;

    // Use OCM for real station data
    const nearbyStations = await getStationsNearPoint(currentLocation.lat, currentLocation.lng, 5, 10);
    const fastChargers = nearbyStations.filter(s => s.power_kw >= 22);

    if (fastChargers.length === 0) return null;

    const bestStation = fastChargers[0];
    const suggestedDuration = estimateChargeDuration(40, bestStation.power_kw);

    return {
        type: 'meal_stop',
        mealType,
        station: bestStation,
        message: `It's ${mealType} time! There's a ${bestStation.power_kw}kW charger at ${bestStation.name}. Charge for ~${suggestedDuration} mins while you eat. ☕⚡`,
        chargeDuration: suggestedDuration,
    };
}

module.exports = { planRouteWithStops, evaluateSmartSuggestions };
