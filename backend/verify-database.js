/**
 * Verify Database Setup for Hosting
 * This script checks if the database is properly configured for hosting
 * Run: node verify-database.js
 */

require('dotenv').config();
const mysql = require('mysql2/promise');

async function verifyDatabase() {
  console.log('🔍 Verifying Database Setup for Hosting...\n');
  
  const config = {
    host: process.env.DB_HOST,
    port: process.env.DB_PORT || 3306,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME || 'electrospot',
    ssl: process.env.DB_SSL === 'true' ? { rejectUnauthorized: false } : false
  };

  const checks = {
    connection: false,
    database: false,
    usersTable: false,
    phoneColumn: false,
    phoneNotNull: false,
    stationsTable: false,
    bookingsTable: false
  };

  try {
    // Check 1: Database Connection
    console.log('1️⃣  Testing database connection...');
    const connection = await mysql.createConnection(config);
    console.log('   ✅ Connected to database');
    checks.connection = true;

    // Check 2: Database exists
    console.log('\n2️⃣  Verifying database exists...');
    const [databases] = await connection.execute(`SHOW DATABASES LIKE '${config.database}'`);
    if (databases.length > 0) {
      console.log(`   ✅ Database '${config.database}' exists`);
      checks.database = true;
    } else {
      console.log(`   ❌ Database '${config.database}' does not exist`);
    }

    // Check 3: Users table
    console.log('\n3️⃣  Checking users table...');
    const [usersTables] = await connection.execute(
      "SHOW TABLES LIKE 'users'"
    );
    if (usersTables.length > 0) {
      console.log('   ✅ Users table exists');
      checks.usersTable = true;

      // Check 4: Phone column
      console.log('\n4️⃣  Checking phone column...');
      const [columns] = await connection.execute('DESCRIBE users');
      const phoneColumn = columns.find(col => col.Field === 'phone');
      
      if (phoneColumn) {
        console.log('   ✅ Phone column exists');
        checks.phoneColumn = true;
        
        // Check 5: Phone column is NOT NULL
        if (phoneColumn.Null === 'NO') {
          console.log('   ✅ Phone column is NOT NULL');
          checks.phoneNotNull = true;
        } else {
          console.log('   ❌ Phone column allows NULL - Run fix-phone-column.js');
        }
      } else {
        console.log('   ❌ Phone column does not exist');
      }

      // Check for NULL phones
      const [nullPhones] = await connection.execute(
        'SELECT COUNT(*) as count FROM users WHERE phone IS NULL OR phone = ""'
      );
      if (nullPhones[0].count > 0) {
        console.log(`   ⚠️  Warning: ${nullPhones[0].count} users have NULL/empty phone numbers`);
      } else {
        console.log('   ✅ No NULL phone numbers found');
      }
    } else {
      console.log('   ❌ Users table does not exist - Run database/schema.sql');
    }

    // Check 6: Charging stations table
    console.log('\n5️⃣  Checking charging_stations table...');
    const [stationsTables] = await connection.execute(
      "SHOW TABLES LIKE 'charging_stations'"
    );
    if (stationsTables.length > 0) {
      console.log('   ✅ Charging stations table exists');
      checks.stationsTable = true;
    } else {
      console.log('   ❌ Charging stations table does not exist - Run database/schema.sql');
    }

    // Check 7: Bookings table
    console.log('\n6️⃣  Checking bookings table...');
    const [bookingsTables] = await connection.execute(
      "SHOW TABLES LIKE 'bookings'"
    );
    if (bookingsTables.length > 0) {
      console.log('   ✅ Bookings table exists');
      checks.bookingsTable = true;
    } else {
      console.log('   ❌ Bookings table does not exist - Run database/schema.sql');
    }

    // Summary
    console.log('\n' + '='.repeat(50));
    console.log('📊 VERIFICATION SUMMARY');
    console.log('='.repeat(50));
    const allChecks = Object.values(checks);
    const passedChecks = allChecks.filter(check => check).length;
    const totalChecks = allChecks.length;

    Object.entries(checks).forEach(([check, passed]) => {
      console.log(`   ${passed ? '✅' : '❌'} ${check}`);
    });

    console.log(`\n   Results: ${passedChecks}/${totalChecks} checks passed\n`);

    if (passedChecks === totalChecks) {
      console.log('✅ All checks passed! Database is ready for hosting.');
    } else {
      console.log('⚠️  Some checks failed. Please fix the issues above.');
      console.log('\n💡 Next steps:');
      if (!checks.phoneNotNull) {
        console.log('   - Run: node fix-phone-column.js');
      }
      if (!checks.usersTable || !checks.stationsTable || !checks.bookingsTable) {
        console.log('   - Run: mysql -h <host> -u <user> -p < database/schema.sql');
      }
    }

    await connection.end();
    process.exit(passedChecks === totalChecks ? 0 : 1);
  } catch (error) {
    console.error('\n❌ Error:', error.message);
    console.error('Error code:', error.code);
    
    if (error.code === 'ECONNREFUSED') {
      console.error('\n💡 Connection refused. Check:');
      console.error('   - Database host is correct');
      console.error('   - Database is running');
      console.error('   - Security group allows connections from your IP');
    } else if (error.code === 'ER_ACCESS_DENIED_ERROR') {
      console.error('\n💡 Access denied. Check:');
      console.error('   - Database username is correct');
      console.error('   - Database password is correct');
    } else if (error.code === 'ER_BAD_DB_ERROR') {
      console.error('\n💡 Database does not exist. Create it first or check DB_NAME in .env');
    }
    
    process.exit(1);
  }
}

verifyDatabase();

