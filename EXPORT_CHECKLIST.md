# 📦 WeebHub - Complete Export Checklist

## ✅ How to Export from Emergent

### Method 1: Using Emergent Export Button (Recommended)
1. Look for **"Download"** or **"Export"** button in the Emergent UI
2. Click to download the entire `/app` folder as a ZIP file
3. Extract the ZIP file on your computer
4. Skip to "After Export Setup" section below

### Method 2: Using File Browser
1. Navigate to the file browser/explorer in Emergent
2. Right-click on `/app` folder
3. Select "Download" or "Export"
4. Save to your computer

### Method 3: Manual File Copy
If the above methods don't work, you can download files individually.
Use the checklist below to ensure you have everything.

---

## 📋 Complete File Checklist

### ✅ Root Level Files
```
☐ README.md                    # Project overview
☐ START_HERE.md               # Quick start guide
☐ LOCAL_DEVELOPMENT_GUIDE.md  # Detailed setup
☐ EXPORT_GUIDE.md             # This guide
☐ .gitignore                  # Git ignore rules
```

### ✅ Backend Files (`/backend`)
```
☐ backend/server.py           # Main API server (CRITICAL)
☐ backend/requirements.txt    # Python dependencies (CRITICAL)
☐ backend/.env               # Configuration (UPDATE AFTER DOWNLOAD)
☐ backend/backend_test.py    # Test suite
```

### ✅ Frontend Files (`/frontend`)

#### Root Frontend Files
```
☐ frontend/package.json       # Node dependencies (CRITICAL)
☐ frontend/yarn.lock          # Exact versions
☐ frontend/app.json           # Expo config (CRITICAL)
☐ frontend/tsconfig.json      # TypeScript config
☐ frontend/metro.config.js    # Metro bundler config
☐ frontend/eslint.config.js   # Linting rules
☐ frontend/.env              # Frontend config (UPDATE AFTER DOWNLOAD)
☐ frontend/.gitignore        # Git ignore
```

#### App Directory (`/frontend/app`)
```
☐ frontend/app/index.tsx      # App entry point (CRITICAL)
```

#### Source Directory (`/frontend/src`)

**Components:**
```
☐ frontend/src/components/PostCard.tsx
☐ frontend/src/components/CommentItem.tsx
```

**Contexts:**
```
☐ frontend/src/contexts/AuthContext.tsx
```

**Navigation:**
```
☐ frontend/src/navigation/index.tsx
```

**Screens:**
```
☐ frontend/src/screens/LoginScreen.tsx
☐ frontend/src/screens/RegisterScreen.tsx
☐ frontend/src/screens/FeedScreen.tsx
☐ frontend/src/screens/CreatePostScreen.tsx
☐ frontend/src/screens/PostDetailScreen.tsx
☐ frontend/src/screens/ProfileScreen.tsx
☐ frontend/src/screens/HashtagScreen.tsx
```

**Services:**
```
☐ frontend/src/services/api.ts
```

**Types:**
```
☐ frontend/src/types/index.ts
```

#### Assets (`/frontend/assets`)
```
☐ frontend/assets/images/icon.png
☐ frontend/assets/images/favicon.png
☐ frontend/assets/images/adaptive-icon.png
☐ frontend/assets/images/splash-icon.png
```

### ✅ Documentation & Test Files (`/memory`)
```
☐ memory/test_credentials.md
```

---

## 📦 Folder Structure After Export

Your downloaded project should look like this:

```
weebhub/                          # Root folder (you can rename this)
│
├── README.md                     # Start here
├── START_HERE.md                 # Quick overview
├── LOCAL_DEVELOPMENT_GUIDE.md    # Detailed guide
├── EXPORT_GUIDE.md              # This file
│
├── backend/                      # FastAPI Backend
│   ├── server.py                # Main API (1 file, ~700 lines)
│   ├── requirements.txt         # Python dependencies
│   ├── .env                     # Configuration
│   └── backend_test.py          # Tests
│
├── frontend/                     # React Native App
│   ├── app/
│   │   └── index.tsx            # Entry point
│   ├── src/
│   │   ├── components/          # 2 components
│   │   ├── contexts/            # 1 context
│   │   ├── navigation/          # 1 navigation
│   │   ├── screens/             # 7 screens
│   │   ├── services/            # 1 API service
│   │   └── types/               # 1 type file
│   ├── assets/                  # Images
│   ├── package.json             # Dependencies
│   ├── app.json                 # Expo config
│   ├── tsconfig.json            # TypeScript
│   ├── metro.config.js          # Bundler
│   └── .env                     # Config (UPDATE!)
│
└── memory/
    └── test_credentials.md       # Test accounts
```

**Total Files:** ~30 files
**Total Size:** ~2-3 MB (excluding node_modules)

---

## 🚀 After Export Setup

### Step 1: Verify You Have Everything

Check that you have all the critical files:
- ✅ `backend/server.py`
- ✅ `backend/requirements.txt`
- ✅ `frontend/package.json`
- ✅ `frontend/app.json`
- ✅ `frontend/app/index.tsx`
- ✅ All 7 screen files

If anything is missing, download it individually.

---

### Step 2: Install Prerequisites

**You need these installed on your computer:**

1. **Node.js** (v18 or higher)
   - Download: https://nodejs.org/
   - Verify: `node --version`

2. **Python** (v3.11 or higher)
   - Download: https://www.python.org/downloads/
   - Verify: `python --version`

3. **MongoDB** (Community Edition)
   - Download: https://www.mongodb.com/try/download/community
   - Start service: `mongod`
   - Verify: It should run on port 27017

4. **Yarn** (Package Manager)
   ```bash
   npm install -g yarn
   ```

5. **Expo CLI** (Optional but helpful)
   ```bash
   npm install -g expo-cli
   ```

---

### Step 3: Backend Setup

Open a terminal and navigate to backend folder:

```bash
cd path/to/your/project/backend

# Create Python virtual environment
python -m venv venv

# Activate virtual environment
# On Windows:
venv\Scripts\activate
# On Mac/Linux:
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt
```

**Update backend/.env file:**
```env
MONGO_URL="mongodb://localhost:27017"
DB_NAME="weebhub_db"

JWT_SECRET_KEY="your_secret_key_change_this"
JWT_ALGORITHM="HS256"
JWT_ACCESS_TOKEN_EXPIRE_MINUTES=10080

# Your Cloudinary credentials (already in file)
CLOUDINARY_CLOUD_NAME="dqsy6r6cy"
CLOUDINARY_API_KEY="452923386428545"
CLOUDINARY_API_SECRET="0cf5G8ZULkIbO1DYZSazMrvUr7c"
```

**Start MongoDB:**
```bash
# Make sure MongoDB is running
mongod
```

**Run Backend:**
```bash
# In backend folder with venv activated
uvicorn server:app --host 0.0.0.0 --port 8001 --reload
```

✅ **Backend should now be running at:** http://localhost:8001

Test it: http://localhost:8001/api

---

### Step 4: Frontend Setup

Open a **new terminal** (keep backend running) and navigate to frontend:

```bash
cd path/to/your/project/frontend

# Install dependencies
yarn install
# or
npm install
```

**Find your computer's IP address:**

- **Windows:** Open CMD and run `ipconfig`
  - Look for "IPv4 Address" (something like 192.168.1.100)
  
- **Mac:** Open Terminal and run `ifconfig | grep "inet "`
  - Look for IP starting with 192.168
  
- **Linux:** Run `ip addr show`
  - Look for inet under your network interface

**Update frontend/.env file:**
```env
EXPO_PUBLIC_BACKEND_URL=http://YOUR_IP_HERE:8001
```

**Example:**
```env
EXPO_PUBLIC_BACKEND_URL=http://192.168.1.100:8001
```

⚠️ **IMPORTANT:** 
- Replace `YOUR_IP_HERE` with your actual IP address
- Do NOT use `localhost` or `127.0.0.1` (won't work on phone)
- Make sure phone is on same WiFi network

**Run Frontend:**
```bash
# In frontend folder
npx expo start
```

Or with Expo CLI:
```bash
expo start
```

✅ **Expo should start and show a QR code**

---

### Step 5: Test on Your Phone

1. **Install Expo Go:**
   - iOS: https://apps.apple.com/app/expo-go/id982107779
   - Android: https://play.google.com/store/apps/details?id=host.exp.exponent

2. **Connect to same WiFi** as your computer

3. **Scan QR code:**
   - iOS: Use Camera app
   - Android: Use Expo Go app's "Scan QR Code" button

4. **Wait for app to load** (first load may take 1-2 minutes)

5. **Test features:**
   - Register new account or login
   - Create post with hashtag
   - Like and comment
   - Upload image
   - Edit profile

---

### Step 6: Verify Everything Works

**Backend Check:**
- Open http://localhost:8001/api in browser
- Should see: `{"message": "WeebHub API - Chat. Post. Play. Anime."}`

**Frontend Check:**
- App loads on phone
- Can register/login
- Can create posts
- Can see feed
- Images upload successfully

**Test Credentials:**
```
Email: test@weebhub.com
Password: test123456
```

---

## 🔧 Common Setup Issues & Fixes

### Issue 1: "Cannot connect to backend"
**Solutions:**
- Check backend is running (terminal should show "Uvicorn running")
- Verify IP address in `frontend/.env` is correct
- Ensure phone is on same WiFi as computer
- Try pinging your computer's IP from phone
- Check firewall isn't blocking port 8001

### Issue 2: "MongoDB connection failed"
**Solutions:**
- Start MongoDB: `mongod` or use MongoDB Compass
- Check MongoDB is running on port 27017
- Verify `MONGO_URL` in `backend/.env`

### Issue 3: "Module not found" errors
**Solutions:**
```bash
# Backend
cd backend
pip install -r requirements.txt

# Frontend
cd frontend
rm -rf node_modules
yarn install
```

### Issue 4: "Expo won't start"
**Solutions:**
```bash
# Clear cache
npx expo start -c

# Or delete and reinstall
rm -rf node_modules
yarn install
npx expo start
```

### Issue 5: "Image upload not working"
**Solutions:**
- Verify Cloudinary credentials in `backend/.env`
- Check backend logs for errors
- Ensure phone has camera/gallery permissions

### Issue 6: Metro bundler errors
**Solutions:**
```bash
# Clear Metro cache
npx expo start -c

# Or manually clear
rm -rf .expo
rm -rf node_modules/.cache
```

---

## 📱 Building APK (After Setup Works)

Once everything runs locally, you can build an APK:

```bash
cd frontend

# Install EAS CLI
npm install -g eas-cli

# Login to Expo (create free account if needed)
eas login

# Configure build
eas build:configure

# Build APK for Android
eas build -p android --profile preview

# Build takes 10-20 minutes
# You'll get a download link when done
```

**Free tier includes limited builds per month**

---

## 💡 Development Tips

### Hot Reload
- Both backend and frontend auto-reload on file changes
- Save file → See changes immediately

### Debugging
- **Backend:** Check terminal for Python errors
- **Frontend:** Shake phone → "Debug" → See logs
- **Network:** Check requests in backend terminal

### Making Changes
- **Screens:** Edit files in `frontend/src/screens/`
- **API:** Edit `backend/server.py`
- **Styles:** Modify StyleSheet in each component
- **Colors:** Search for `#FF1493` and `#0c0c0c` to change theme

### Testing
```bash
# Backend tests
cd backend
python backend_test.py

# Frontend - use Expo Go for manual testing
```

---

## 📚 Next Steps After Setup

### Customize Your App
1. Change app name in `frontend/app.json`
2. Replace icon and splash screen in `frontend/assets/`
3. Modify colors in component StyleSheets
4. Add your own features

### Deploy (Optional)
- **Backend:** Render.com, Railway.app, Heroku (free tiers)
- **Database:** MongoDB Atlas (free tier)
- **Frontend:** Update `EXPO_PUBLIC_BACKEND_URL` to production URL

### Share with Friends
1. Build APK using EAS
2. Share the APK file
3. They can install without Play Store

---

## ✅ Setup Checklist

Before you start development, make sure:

- [ ] Downloaded all files from checklist
- [ ] Installed Node.js, Python, MongoDB
- [ ] Created Python virtual environment
- [ ] Installed backend dependencies (`pip install -r requirements.txt`)
- [ ] Installed frontend dependencies (`yarn install`)
- [ ] Updated `backend/.env` with your settings
- [ ] Updated `frontend/.env` with your IP address
- [ ] Started MongoDB service
- [ ] Started backend server (port 8001)
- [ ] Started Expo (scanned QR code)
- [ ] App loads on phone
- [ ] Can register/login
- [ ] All features work

---

## 🎉 You're All Set!

Your WeebHub app is now running locally:

- ✅ **Backend** running on your computer
- ✅ **Frontend** running via Expo
- ✅ **Phone** connected and testing
- ✅ **No cloud dependencies**
- ✅ **100% free**
- ✅ **Full control**

**Happy coding! 🎌**

---

## 📞 Need Help?

**Check these in order:**
1. This file (EXPORT_CHECKLIST.md)
2. LOCAL_DEVELOPMENT_GUIDE.md
3. README.md
4. Backend/frontend logs for errors

**Common commands:**
```bash
# Restart backend
cd backend
source venv/bin/activate
uvicorn server:app --reload --port 8001

# Restart frontend
cd frontend
npx expo start -c

# Check what's using port
# Mac/Linux: lsof -i :8001
# Windows: netstat -ano | findstr :8001
```

---

**WeebHub - Local Development Ready! 🚀**

*No deployment costs. No subscriptions. Just you and your app.*
