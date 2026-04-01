const fs = require('fs');
const path = require('path');

console.log('🎌 WeebHub Project Generator');
console.log('Creating complete anime social app...\n');

const projectDir = 'weebhub';

// Create directory if it doesn't exist
if (!fs.existsSync(projectDir)) {
  fs.mkdirSync(projectDir);
}

process.chdir(projectDir);

// Create all directories
const dirs = [
  'backend',
  'frontend/app',
  'frontend/src/components',
  'frontend/src/contexts',
  'frontend/src/navigation',
  'frontend/src/screens',
  'frontend/src/services',
  'frontend/src/types',
  'frontend/assets/images',
  'memory'
];

console.log('📁 Creating directories...');
dirs.forEach(dir => {
  fs.mkdirSync(dir, { recursive: true });
});
console.log('✅ Directories created\n');

// Download the complete project as a ZIP or access files from your Emergent workspace
console.log('📥 To get all project files:');
console.log('');
console.log('OPTION 1: Access Files in Emergent');
console.log('   Look for file browser/explorer in the Emergent UI');
console.log('   Navigate to /app folder');
console.log('   Copy files to your weebhub/ directory');
console.log('');
console.log('OPTION 2: Download Individual Files');
console.log('   Visit: https://github.com/YOUR_USERNAME/weebhub');
console.log('   Or use the file paths I provide');
console.log('');
console.log('File paths you need:');
console.log('   /app/backend/server.py');
console.log('   /app/backend/requirements.txt');
console.log('   /app/backend/.env');
console.log('   /app/frontend/package.json');
console.log('   /app/frontend/app.json');
console.log('   /app/frontend/app/index.tsx');
console.log('   /app/frontend/src/**/*');
console.log('');
console.log('✅ Directory structure created!');
console.log('📂 Project folder: ' + path.resolve('.'));
console.log('');
console.log('Next steps:');
console.log('1. Copy all files from Emergent to this folder');
console.log('2. Run: cd backend && pip install -r requirements.txt');
console.log('3. Run: cd frontend && yarn install');
console.log('4. Start MongoDB');
console.log('5. Run backend: uvicorn server:app --reload');
console.log('6. Run frontend: npx expo start');
