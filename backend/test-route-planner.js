/**
 * Test script for the EV Route Planner logic
 * 
 * Usage: MAPBOX_ACCESS_TOKEN=xxx OCM_API_KEY=xxx node test-route-planner.js
 */

require('dotenv').config();

const { planRouteWithStops } = require('./utils/trip_logic');

async function runTests() {
    console.log('🧪 Testing EV Route Planner\n');

    // Test 1: Short trip — no stops needed
    console.log('--- Test 1: Short trip (Kalamassery → Kochi, ~15 km) ---');
    try {
        const result1 = await planRouteWithStops(
            { lat: 10.0553, lng: 76.3208 },  // Kalamassery
            { lat: 9.9312, lng: 76.2673 },    // Kochi
            80,   // 80% battery
            300   // 300 km range
        );
        console.log(`  ✅ Distance: ${result1.total_distance_km} km`);
        console.log(`  ✅ Stops: ${result1.stops.length}`);
        console.log(`  ✅ Needs Charging: ${result1.needs_charging}`);
        console.log(`  ✅ Arrival Battery: ${result1.arrival_battery_pct}%`);
        console.log(`  ✅ Message: ${result1.message}`);
        console.assert(result1.stops.length === 0, 'Short trip should need no stops');
    } catch (e) {
        console.error('  ❌ Error:', e.message);
    }

    console.log('');

    // Test 2: Long trip — stops needed
    console.log('--- Test 2: Long trip (Kalamassery → Bangalore, ~550 km) ---');
    try {
        const result2 = await planRouteWithStops(
            { lat: 10.0553, lng: 76.3208 },  // Kalamassery
            { lat: 12.9716, lng: 77.5946 },  // Bangalore
            75,   // 75% battery
            300   // 300 km range
        );
        console.log(`  ✅ Distance: ${result2.total_distance_km} km`);
        console.log(`  ✅ Stops: ${result2.stops.length}`);
        console.log(`  ✅ Needs Charging: ${result2.needs_charging}`);
        console.log(`  ✅ Arrival Battery: ${result2.arrival_battery_pct}%`);
        console.log(`  ✅ Driving Duration: ${result2.driving_duration_min} min`);
        console.log(`  ✅ Charging Duration: ${result2.charging_duration_min} min`);
        console.log(`  ✅ Total Duration: ${result2.total_duration_min} min`);
        console.log(`  ✅ Message: ${result2.message}`);

        if (result2.stops.length > 0) {
            console.log('\n  Charging Stops:');
            result2.stops.forEach((stop, i) => {
                console.log(`    Stop ${i + 1}: ${stop.name}`);
                console.log(`      📍 ${stop.distance_from_start_km} km from start`);
                console.log(`      ⚡ ${stop.power_kw} kW (${stop.connector_type})`);
                console.log(`      🔋 ${stop.battery_at_arrival}% → ${stop.battery_at_departure}%`);
                console.log(`      ⏱️  ~${stop.charge_duration_mins} min charge`);
            });
        }
    } catch (e) {
        console.error('  ❌ Error:', e.message);
    }

    console.log('');

    // Test 3: Very low battery
    console.log('--- Test 3: Low battery trip (Kochi → Thrissur, ~80 km, 20% battery) ---');
    try {
        const result3 = await planRouteWithStops(
            { lat: 9.9312, lng: 76.2673 },    // Kochi
            { lat: 10.5276, lng: 76.2144 },   // Thrissur
            20,   // 20% battery
            200   // 200 km range
        );
        console.log(`  ✅ Distance: ${result3.total_distance_km} km`);
        console.log(`  ✅ Stops: ${result3.stops.length}`);
        console.log(`  ✅ Arrival Battery: ${result3.arrival_battery_pct}%`);
        console.log(`  ✅ Message: ${result3.message}`);
    } catch (e) {
        console.error('  ❌ Error:', e.message);
    }

    console.log('\n🏁 Tests complete');
}

runTests();
