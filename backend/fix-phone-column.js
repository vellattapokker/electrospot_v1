/**
 * Script to verify and fix phone column in users table
 * This ensures the phone column is NOT NULL and has the correct constraint
 * Run: node fix-phone-column.js
 */

require('dotenv').config();
const mysql = require('mysql2/promise');

async function fixPhoneColumn() {
  console.log('🔧 Checking and fixing phone column...\n');
  
  const config = {
    host: process.env.DB_HOST,
    port: process.env.DB_PORT || 3306,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME || 'electrospot',
  };

  if (!config.host || !config.user || !config.password) {
    console.error('❌ Error: Database credentials not found in environment variables');
    console.error('   Please set DB_HOST, DB_USER, and DB_PASSWORD in your .env file');
    process.exit(1);
  }

  try {
    const connection = await mysql.createConnection(config);
    console.log('✅ Connected to database\n');

    // Check current table structure
    console.log('📋 Checking current table structure...');
    const [columns] = await connection.execute('DESCRIBE users');
    const phoneColumn = columns.find(col => col.Field === 'phone');
    
    if (!phoneColumn) {
      console.error('❌ Phone column not found in users table!');
      await connection.end();
      process.exit(1);
    }

    console.log('Current phone column:', JSON.stringify(phoneColumn, null, 2));
    console.log('Phone allows NULL?', phoneColumn.Null === 'YES' ? 'YES ❌' : 'NO ✅');
    console.log('Phone type:', phoneColumn.Type);
    console.log('');

    // Check for existing NULL phone values
    const [nullPhones] = await connection.execute(
      'SELECT COUNT(*) as count FROM users WHERE phone IS NULL OR phone = ""'
    );
    const nullCount = nullPhones[0].count;
    console.log(`Found ${nullCount} users with NULL or empty phone numbers\n`);

    if (nullCount > 0) {
      console.log('⚠️  Warning: Found users with NULL or empty phone numbers');
      console.log('   These need to be fixed before making the column NOT NULL\n');
      
      // Show users with NULL phones
      const [nullUsers] = await connection.execute(
        'SELECT id, name, email, phone FROM users WHERE phone IS NULL OR phone = "" LIMIT 10'
      );
      console.log('Users with NULL/empty phones:');
      nullUsers.forEach(user => {
        console.log(`  - ID: ${user.id}, Name: ${user.name}, Email: ${user.email}, Phone: ${user.phone || '(NULL)'}`);
      });
      console.log('');
    }

    // Fix NULL phone values first (set a placeholder if needed)
    if (nullCount > 0) {
      console.log('🔧 Fixing NULL phone values...');
      const [updateResult] = await connection.execute(
        'UPDATE users SET phone = CONCAT("PENDING_", id) WHERE phone IS NULL OR phone = ""'
      );
      console.log(`✅ Updated ${updateResult.affectedRows} users with placeholder phone numbers\n`);
    }

    // Make phone column NOT NULL if it's not already
    if (phoneColumn.Null === 'YES') {
      console.log('🔧 Making phone column NOT NULL...');
      try {
        await connection.execute('ALTER TABLE users MODIFY phone VARCHAR(20) NOT NULL');
        console.log('✅ Phone column is now NOT NULL\n');
      } catch (error) {
        if (error.code === 'ER_BAD_NULL_ERROR') {
          console.error('❌ Cannot make column NOT NULL: There are still NULL values in the table');
          console.error('   Please fix all NULL phone values first');
        } else {
          throw error;
        }
      }
    } else {
      console.log('✅ Phone column is already NOT NULL\n');
    }

    // Verify the change
    const [updatedColumns] = await connection.execute('DESCRIBE users');
    const updatedPhoneColumn = updatedColumns.find(col => col.Field === 'phone');
    console.log('Updated phone column:', JSON.stringify(updatedPhoneColumn, null, 2));
    console.log('Phone allows NULL?', updatedPhoneColumn.Null === 'YES' ? 'YES ❌' : 'NO ✅');
    console.log('');

    // Final check for NULL phones (should return 0)
    const [finalCheck] = await connection.execute(
      'SELECT COUNT(*) as count FROM users WHERE phone IS NULL'
    );
    console.log(`Final check: ${finalCheck[0].count} users with NULL phone numbers (should be 0)`);

    if (finalCheck[0].count === 0) {
      console.log('\n✅ SUCCESS: All phone numbers are set and column is NOT NULL!');
    } else {
      console.log('\n⚠️  WARNING: There are still NULL phone numbers in the database');
    }

    await connection.end();
    console.log('\n✅ Script completed!');
    process.exit(0);
  } catch (error) {
    console.error('\n❌ Error:', error.message);
    console.error('Error code:', error.code);
    process.exit(1);
  }
}

fixPhoneColumn();

