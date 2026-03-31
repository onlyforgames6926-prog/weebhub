# WeebHub - Local Development Guide 🚀

## 100% FREE Development Setup - No Deployment Credits Needed!

This guide will help you run WeebHub completely free on your local machine and test on your phone using Expo Go.

---

## 📱 Option 1: Test NOW Using Current Expo Tunnel (EASIEST)

### Your app is already running! Just scan the QR code:

1. **Install Expo Go** on your phone:
   - iOS: https://apps.apple.com/app/expo-go/id982107779
   - Android: https://play.google.com/store/apps/details?id=host.exp.exponent

2. **Scan the QR code** from the Expo preview panel in Emergent

3. **Start testing immediately!** All features are working:
   - Register new account
   - Create posts with hashtags
   - Like and comment
   - Upload images
   - Browse feed

**Current Status:** ✅ Backend running | ✅ Frontend tunnel active | ✅ All features tested

---

## 💻 Option 2: Download & Run Locally (Complete Control)

### Step 1: Export Your Project

You can download the entire project source code from Emergent:
- Click on the download/export button in the UI
- OR use the file explorer to download the `/app` folder

### Step 2: Local Setup Requirements

**Install these on your computer:**
```bash
# Node.js (v18 or higher)
https://nodejs.org/

# MongoDB Community Edition
https://www.mongodb.com/try/download/community

# Python 3.11+
https://www.python.org/downloads/

# Yarn package manager
npm install -g yarn

# Expo CLI
npm install -g expo-cli
```

### Step 3: Backend Setup (FastAPI + MongoDB)

```bash
# Navigate to backend folder
cd backend

# Create Python virtual environment
python -m venv venv

# Activate virtual environment
# On Windows:
venv\Scripts\activate
# On Mac/Linux:
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Create .env file with your settings
# Copy from backend/.env and update if needed

# Start MongoDB (make sure it's running on localhost:27017)

# Run backend server
uvicorn server:app --host 0.0.0.0 --port 8001 --reload
```

**Backend will be available at:** http://localhost:8001

### Step 4: Frontend Setup (Expo React Native)

```bash
# Navigate to frontend folder
cd frontend

# Install dependencies
yarn install

# Create .env file for local development
echo "EXPO_PUBLIC_BACKEND_URL=http://YOUR_LOCAL_IP:8001" > .env
# Replace YOUR_LOCAL_IP with your computer's IP address (e.g., 192.168.1.100)
# To find your IP:
# Windows: ipconfig
# Mac/Linux: ifconfig or ip addr

# Start Expo development server
npx expo start
```

### Step 5: Test on Your Phone

1. Make sure your phone is on the **same WiFi network** as your computer
2. Open **Expo Go** app on your phone
3. Scan the QR code from the Expo terminal
4. App will load and connect to your local backend

---

## 🔧 Configuration Files

### Backend Configuration (`backend/.env`)
```env
MONGO_URL="mongodb://localhost:27017"
DB_NAME="weebhub_db"

# JWT Configuration
JWT_SECRET_KEY="your_secret_key_here_change_in_production"
JWT_ALGORITHM="HS256"
JWT_ACCESS_TOKEN_EXPIRE_MINUTES=10080

# Cloudinary Configuration (Your existing credentials)
CLOUDINARY_CLOUD_NAME="dqsy6r6cy"
CLOUDINARY_API_KEY="452923386428545"
CLOUDINARY_API_SECRET="0cf5G8ZULkIbO1DYZSazMrvUr7c"
```

### Frontend Configuration (`frontend/.env`)
```env
# For local development, replace with your computer's IP
EXPO_PUBLIC_BACKEND_URL=http://192.168.1.100:8001
```

**Important:** Replace `192.168.1.100` with your actual local IP address!

---

## 📦 Building Production APK (Manual - FREE)

### For Android APK:

```bash
cd frontend

# Install EAS CLI (Expo Application Services)
npm install -g eas-cli

# Login to Expo (free account)
eas login

# Configure build
eas build:configure

# Build APK (select "All" when asked about platforms)
eas build -p android --profile preview

# Download the APK and install on your phone
```

### For iOS (requires Mac):

```bash
# Build for iOS
eas build -p ios --profile preview

# Follow Expo's instructions for TestFlight or direct installation
```

---

## 🐛 Common Issues & Solutions

### Issue 1: "Cannot connect to backend"
**Solution:** Make sure backend is running and you're using the correct IP address in `EXPO_PUBLIC_BACKEND_URL`

### Issue 2: "MongoDB connection failed"
**Solution:** 
- Start MongoDB service
- Verify it's running on port 27017
- Check MongoDB logs

### Issue 3: "Image upload not working"
**Solution:** Cloudinary credentials are already configured. Make sure backend is running.

### Issue 4: "App crashes on startup"
**Solution:** 
- Clear Metro bundler cache: `npx expo start -c`
- Restart Expo Go app
- Check that backend is accessible

### Issue 5: "TypeError: Cannot read property"
**Solution:** This usually means a missing dependency. Run `yarn install` again.

---

## 📁 Project Structure

```
app/
├── backend/
│   ├── server.py          # FastAPI backend with all APIs
│   ├── requirements.txt   # Python dependencies
│   └── .env              # Backend configuration
│
├── frontend/
│   ├── app/
│   │   └── index.tsx     # App entry point
│   ├── src/
│   │   ├── screens/      # All app screens
│   │   ├── components/   # Reusable components
│   │   ├── contexts/     # React contexts (Auth)
│   │   ├── services/     # API services
│   │   ├── types/        # TypeScript types
│   │   └── navigation/   # Navigation setup
│   ├── package.json      # Node dependencies
│   ├── app.json          # Expo configuration
│   └── .env             # Frontend configuration
│
└── memory/
    └── test_credentials.md  # Test user credentials
```

---

## 🧪 Test Credentials

Use these to test the app:

**User 1:**
- Email: test@weebhub.com
- Password: test123456

**User 2:**
- Email: anime@fan.com
- Password: anime123456

**Or create your own account using the Register screen!**

---

## 🎯 Development Workflow

1. **Make code changes** in your editor (VS Code, etc.)
2. **Backend auto-reloads** with `--reload` flag
3. **Frontend auto-reloads** when you save files
4. **Test on phone** immediately via Expo Go
5. **No deployment needed** - everything runs locally!

---

## 🚀 Next Steps

### To Continue Development:
- Modify screens in `frontend/src/screens/`
- Add new API endpoints in `backend/server.py`
- Customize styling and colors
- Add Phase 2 features (chat, games)

### To Share with Friends:
- Build APK using EAS Build (free)
- Share the APK file
- Or share your Expo development URL

### To Deploy Later (Optional):
- Use free hosting: Render.com, Railway.app, Heroku
- Deploy backend and frontend separately
- Update `EXPO_PUBLIC_BACKEND_URL` to production URL

---

## 💰 Cost Breakdown

- **Expo Go Development:** FREE ✅
- **Local Development:** FREE ✅
- **MongoDB Local:** FREE ✅
- **Cloudinary (your account):** Free tier included ✅
- **EAS Build (APK creation):** Limited free builds ✅
- **Hosting (optional):** Many free options available ✅

**You can develop, test, and build APKs completely free!**

---

## 📞 Support

If you need help:
1. Check the error logs in terminal
2. Restart backend and frontend
3. Clear Metro cache: `npx expo start -c`
4. Check this guide for common issues

---

## 🎨 Customization Ideas

- Change theme colors in component styles
- Add more anime categories
- Implement user following system
- Add anime recommendations
- Create watch lists
- Add GIF support
- Implement dark/light theme toggle

---

**Happy Coding! 🎌**

Built with ❤️ for anime fans everywhere.

"Chat. Post. Play. Anime." - WeebHub
