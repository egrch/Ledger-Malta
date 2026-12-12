// Generate UUID columns for all models with @map() decorators
// This script creates default values for gen_random_uuid() in v5.x format

const uuid = require('crypto').randomInt(0x10000000, 0xFFFFFFFF).toString(16).padStart(8, '0') + '_' + 
             require('crypto').randomInt(0x100000000000, 0xFFFFFFFFFFFFFFFF).toString(16).padStart(16, '0');

console.log('Generated UUID:', uuid);
// Output the same UUID for all gen_random_uuid() references in schema
