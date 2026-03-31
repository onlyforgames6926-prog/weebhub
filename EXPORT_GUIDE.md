# 📦 How to Export & Download WeebHub

## Method 1: Download from Emergent (Easiest)

### Option A: Using Emergent UI
1. Look for the **Download/Export** button in the Emergent interface
2. Click to download the entire `/app` folder as a ZIP file
3. Extract the ZIP on your computer
4. Follow the setup instructions in `LOCAL_DEVELOPMENT_GUIDE.md`

### Option B: Using File Explorer
1. Navigate through the file explorer in Emergent
2. Right-click on the `/app` folder
3. Select "Download" or "Export"
4. Save to your computer

---

## Method 2: Manual File Download

If you don't see an export button, you can download files manually:

### Essential Files to Download:

#### Backend Files:
```
backend/
├── server.py                 # Main API server
├── requirements.txt          # Python dependencies
└── .env                      # Configuration (update secrets!)
```

#### Frontend Files:
```
frontend/
├── app/
│   └── index.tsx
├── src/
│   ├── components/
│   │   ├── PostCard.tsx
│   │   └── CommentItem.tsx
│   ├── contexts/
│   │   └── AuthContext.tsx
│   ├── navigation/
│   │   └── index.tsx
│   ├── screens/
│   │   ├── LoginScreen.tsx
│   │   ├── RegisterScreen.tsx
│   │   ├── FeedScreen.tsx
│   │   ├── CreatePostScreen.tsx
│   │   ├── PostDetailScreen.tsx
│   │   ├── ProfileScreen.tsx
│   │   └── HashtagScreen.tsx
│   ├── services/
│   │   └── api.ts
│   └── types/
│       └── index.ts
├── package.json
├── app.json
├── tsconfig.json
├── metro.config.js
└── .env                      # Update with your local IP!
```

#### Documentation:
```
README.md
LOCAL_DEVELOPMENT_GUIDE.md
memory/test_credentials.md
```

---

## Method 3: Clone via Git (If Connected)

If your Emergent project is connected to GitHub:

```bash
git clone YOUR_REPO_URL
cd YOUR_REPO_NAME
```

---

## After Download: Setup Steps

### 1. Install Dependencies

**Backend:**
```bash
cd backend
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
```

**Frontend:**
```bash
cd frontend
yarn install
# or
npm install
```

### 2. Update Configuration

**Backend (.env):**
- Keep your Cloudinary credentials
- Update JWT_SECRET_KEY for production
- Ensure MONGO_URL points to your local MongoDB

**Frontend (.env):**
```env
EXPO_PUBLIC_BACKEND_URL=http://YOUR_LOCAL_IP:8001
```

Replace `YOUR_LOCAL_IP` with your computer's IP address:
- **Windows:** Run `ipconfig` in CMD
- **Mac/Linux:** Run `ifconfig` or `ip addr`

### 3. Run the App

**Start Backend:**
```bash
cd backend
source venv/bin/activate
uvicorn server:app --host 0.0.0.0 --port 8001 --reload
```

**Start Frontend:**
```bash
cd frontend
npx expo start
```

**Open on Phone:**
- Install Expo Go
- Scan the QR code
- Enjoy!

---

## 🎯 What You'll Get

### Complete Working App
- ✅ Full source code for backend and frontend
- ✅ All features working locally
- ✅ No deployment dependencies
- ✅ Ready to customize and extend

### Documentation
- ✅ Comprehensive setup guide
- ✅ API documentation
- ✅ Test credentials
- ✅ Troubleshooting tips

### Freedom to:
- 🔧 Modify any feature
- 🎨 Customize the design
- 📱 Build your own APK/IPA
- 🚀 Deploy anywhere you want
- 💰 **No ongoing costs or subscriptions!**

---

## 📱 Building Your Own APK (Free)

Once you have the code locally:

```bash
cd frontend

# Install EAS CLI (Expo's build service)
npm install -g eas-cli

# Login to your free Expo account
eas login

# Build Android APK
eas build -p android --profile preview

# Build iOS (requires Mac)
eas build -p ios --profile preview
```

**Note:** Expo provides limited free builds per month. After that, you can:
- Use local builds (requires Android Studio or Xcode)
- Wait for next month's free builds
- Or use alternative build services

---

## 💡 Tips

### For Development
- Use `npx expo start -c` to clear Metro bundler cache
- Keep backend and frontend running in separate terminals
- Check logs for errors

### For Production
- Change all secrets in `.env` files
- Use a production MongoDB instance
- Deploy backend to a cloud service (Render, Railway, etc.)
- Update `EXPO_PUBLIC_BACKEND_URL` to your production API

### For Sharing
- Build APK and share the file
- Friends can install without Play Store
- Or publish to Google Play Store later

---

## 🆘 Need Help?

1. **Read the guides:**
   - `README.md` - Overview and quick start
   - `LOCAL_DEVELOPMENT_GUIDE.md` - Detailed setup
   
2. **Check for errors:**
   - Backend: Check terminal for Python errors
   - Frontend: Check Expo logs and phone console
   
3. **Common fixes:**
   - Restart both servers
   - Clear Metro cache: `npx expo start -c`
   - Verify MongoDB is running
   - Check that IP address is correct

---

## ✅ Checklist

Before you start development:
- [ ] Downloaded all files
- [ ] Installed Node.js, Python, MongoDB
- [ ] Updated `.env` files with correct values
- [ ] Installed dependencies (backend & frontend)
- [ ] Started MongoDB service
- [ ] Started backend server (port 8001)
- [ ] Started Expo (scanned QR code)
- [ ] Tested on phone with Expo Go

---

## 🎉 You're All Set!

Your WeebHub app is now:
- ✅ **Running locally** - No cloud dependencies
- ✅ **Fully functional** - All features working
- ✅ **Customizable** - Modify anything you want
- ✅ **Free** - No subscriptions or deployment costs
- ✅ **Portable** - Works on any computer
- ✅ **Yours** - Complete ownership of the code

**Happy coding! 🎌**

---

*For more details, see `LOCAL_DEVELOPMENT_GUIDE.md`*
