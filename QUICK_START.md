# 🚀 WeebHub - Quick Export & Setup Reference

## 📥 STEP 1: Export from Emergent

### Option A: One-Click Export (Easiest)
```
1. Click "Download" or "Export" button in Emergent
2. Save the ZIP file
3. Extract to your computer
4. Done! ✅
```

### Option B: Manual Download
See `EXPORT_CHECKLIST.md` for complete file list

---

## 💻 STEP 2: Quick Local Setup

### Prerequisites (One-time install)
```bash
# Install Node.js from https://nodejs.org/
# Install Python from https://www.python.org/
# Install MongoDB from https://www.mongodb.com/try/download/community

# Then install these globally:
npm install -g yarn
npm install -g expo-cli (optional)
```

### Backend Setup (5 minutes)
```bash
cd backend

# Windows:
python -m venv venv
venv\Scripts\activate

# Mac/Linux:
python -m venv venv
source venv/bin/activate

pip install -r requirements.txt
```

**Edit backend/.env:**
- Keep Cloudinary credentials as-is
- Change JWT_SECRET_KEY if deploying to production

**Start backend:**
```bash
# Make sure MongoDB is running first
mongod

# Then start backend
uvicorn server:app --host 0.0.0.0 --port 8001 --reload
```

✅ Backend running at: http://localhost:8001

---

### Frontend Setup (5 minutes)
```bash
cd frontend
yarn install
```

**Edit frontend/.env:**
```env
# Replace YOUR_IP with your actual IP address
EXPO_PUBLIC_BACKEND_URL=http://YOUR_IP:8001
```

**Find your IP:**
- Windows: `ipconfig` (look for IPv4)
- Mac: `ifconfig | grep inet` (look for 192.168.x.x)
- Linux: `ip addr show`

**Start frontend:**
```bash
npx expo start
```

---

## 📱 STEP 3: Test on Phone

```
1. Install "Expo Go" app from App Store / Play Store
2. Connect phone to same WiFi as computer
3. Scan QR code from terminal
4. Wait for app to load
5. Done! ✅
```

**Test Login:**
- Email: test@weebhub.com
- Password: test123456

---

## 🔧 Quick Troubleshooting

### "Can't connect to backend"
```bash
# Check backend is running
curl http://localhost:8001/api

# Update frontend/.env with correct IP
# Make sure phone is on same WiFi
```

### "MongoDB error"
```bash
# Start MongoDB
mongod

# Or use MongoDB Compass GUI
```

### "Expo won't start"
```bash
# Clear cache
npx expo start -c

# Or reinstall
rm -rf node_modules
yarn install
```

### "Module not found"
```bash
# Backend
pip install -r requirements.txt

# Frontend
yarn install
```

---

## 📦 Files You Need (Minimum)

### Critical Backend Files:
```
✅ backend/server.py
✅ backend/requirements.txt
✅ backend/.env
```

### Critical Frontend Files:
```
✅ frontend/package.json
✅ frontend/app.json
✅ frontend/app/index.tsx
✅ frontend/.env
✅ frontend/src/ (entire folder)
```

**Total:** ~30 files, 2-3 MB

---

## 🎯 Development Commands

### Daily Development
```bash
# Terminal 1 - Backend
cd backend
source venv/bin/activate  # Windows: venv\Scripts\activate
uvicorn server:app --reload --port 8001

# Terminal 2 - Frontend
cd frontend
npx expo start

# Terminal 3 - MongoDB (if not running as service)
mongod
```

### Making Changes
- Edit files
- Save
- Changes auto-reload
- See updates on phone instantly

### Building APK
```bash
cd frontend
npm install -g eas-cli
eas login
eas build -p android --profile preview
```

---

## 📚 Documentation

**Read in this order:**
1. `EXPORT_CHECKLIST.md` - Complete export guide
2. `LOCAL_DEVELOPMENT_GUIDE.md` - Detailed setup
3. `README.md` - Full documentation
4. `START_HERE.md` - Overview

---

## ✅ Setup Checklist

Quick verification:

- [ ] Downloaded project from Emergent
- [ ] Installed Node.js, Python, MongoDB
- [ ] Backend dependencies installed
- [ ] Frontend dependencies installed
- [ ] Updated both .env files
- [ ] MongoDB running
- [ ] Backend running (port 8001)
- [ ] Frontend running (Expo)
- [ ] Phone connected via Expo Go
- [ ] App loads successfully
- [ ] Can login and test features

---

## 💰 Cost: $0.00

Everything is FREE:
- ✅ Local development
- ✅ Expo Go testing
- ✅ Source code
- ✅ APK builds (limited free)
- ✅ No subscriptions

---

## 🎉 You're Ready!

**Project Structure:**
```
weebhub/
├── backend/          # Python FastAPI
├── frontend/         # React Native Expo
├── README.md         # Full docs
└── [guides].md       # Setup guides
```

**3 Ways to Run:**
1. 📱 Test now with Expo Go (instant)
2. 💻 Download and run locally (full control)
3. 📦 Build APK (share with friends)

**Commands to Remember:**
```bash
# Backend
cd backend && source venv/bin/activate && uvicorn server:app --reload --port 8001

# Frontend
cd frontend && npx expo start

# Clear cache
npx expo start -c
```

---

**WeebHub - "Chat. Post. Play. Anime." 🎌**

Need help? Check `EXPORT_CHECKLIST.md` or `LOCAL_DEVELOPMENT_GUIDE.md`

**Your app, your code, your way. No deployment costs required! 🚀**
