/**
 * @type {import('jest').Config}
 */
module.exports = {
  // Test file patterns - explicit path matching
  testMatch: [
    '**/__tests__/**/*.?([mc])[jt]s?(x)',
    '**/?(*.)+(spec|test).?([mc])[jt]s?(x)',
    '/home/mg/emanuelgrech/jstarfitness/Ledger_Malta/tests/smoke/template.js'
  ],
  
  // Transform configuration for ES modules
  transform: {
    '^.+\\.(js|jsx)$': ['babel-jest', { presets: ['@babel/preset-env'] }],
  },
  
  // Test environment
  testEnvironment: 'node',
  
  // Use default extensions
  moduleFileExtensions: ['js', 'jsx', 'json'],
};
