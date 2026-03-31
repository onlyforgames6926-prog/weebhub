# WeebHub 🎌

> Chat. Post. Play. Anime.

A mobile-first social platform exclusively for anime fans. Share your thoughts, post anime content, interact with the community, and more!

![Status](https://img.shields.io/badge/status-MVP%20Complete-brightgreen)
![Platform](https://img.shields.io/badge/platform-iOS%20%7C%20Android-blue)
![License](https://img.shields.io/badge/license-MIT-green)

---

## 🌟 Features

### Current (MVP - Phase 1)
- ✅ **User Authentication** - Secure JWT-based email/password login
- ✅ **Post System** - Share text + images with automatic hashtag extraction
- ✅ **Feed** - Infinite scrolling with latest and trending posts
- ✅ **Engagement** - Like/unlike posts and add comments
- ✅ **User Profiles** - Customizable profiles with bio and favorite anime
- ✅ **Hashtag Filtering** - Click hashtags to find related content (#Naruto, #AOT, etc.)
- ✅ **Image Upload** - Secure Cloudinary integration
- ✅ **Dark Mode** - Beautiful dark theme optimized for OLED

### Coming Soon
- 🔜 **Phase 2:** Group chat and anime discussion rooms
- 🔜 **Phase 3:** Mini games (Guess the anime, quiz, word chain)
- 🔜 **Phase 4:** User ranking and XP system

---

## 🛠️ Tech Stack

### Backend
- **FastAPI** - Modern Python web framework
- **MongoDB** - NoSQL database for flexible data storage
- **JWT** - Secure authentication
- **Cloudinary** - Image hosting and optimization
- **Bcrypt** - Password hashing

### Frontend
- **React Native** - Cross-platform mobile development
- **Expo** - React Native toolchain
- **React Navigation** - Native navigation
- **Axios** - API communication
- **AsyncStorage** - Local data persistence
- **Expo Image Picker** - Camera and gallery access

---

## 📱 Quick Start

### Prerequisites
- Node.js 18+
- Python 3.11+
- MongoDB
- Expo Go app on your phone

### Installation

1. **Clone/Download this project**

2. **Backend Setup**
```bash
cd backend
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
pip install -r requirements.txt
uvicorn server:app --host 0.0.0.0 --port 8001 --reload
```

3. **Frontend Setup**
```bash
cd frontend
yarn install
# Update .env with your local IP
npx expo start
```

4. **Scan QR code** with Expo Go app on your phone!

📚 **For detailed instructions, see [LOCAL_DEVELOPMENT_GUIDE.md](LOCAL_DEVELOPMENT_GUIDE.md)**

---

## 🎯 Usage

### Test Credentials
- **Email:** test@weebhub.com
- **Password:** test123456

### Or create your own account!

---

## 📂 Project Structure

```
weebhub/
├── backend/              # FastAPI backend
│   ├── server.py        # Main API server
│   ├── requirements.txt # Python dependencies
│   └── .env            # Configuration
│
├── frontend/            # React Native app
│   ├── app/            # Expo Router pages
│   ├── src/
│   │   ├── screens/    # App screens
│   │   ├── components/ # Reusable UI components
│   │   ├── contexts/   # React contexts
│   │   ├── services/   # API services
│   │   └── navigation/ # Navigation setup
│   ├── package.json
│   └── app.json        # Expo configuration
│
└── memory/             # Documentation and credentials
```

---

## 🎨 Screenshots

*Screenshots coming soon!*

---

## 🧪 Testing

### Backend Tests
```bash
cd backend
python backend_test.py
```
**Result:** 31/31 tests passed ✅

### Frontend Tests
- Automated mobile testing complete
- All screens verified on iPhone 14 (390x844)
- 100% feature coverage ✅

---

## 🚀 Building for Production

### Android APK
```bash
cd frontend
npm install -g eas-cli
eas build -p android --profile preview
```

### iOS
```bash
eas build -p ios --profile preview
```

---

## 🔐 Environment Variables

### Backend (.env)
```env
MONGO_URL=mongodb://localhost:27017
DB_NAME=weebhub_db
JWT_SECRET_KEY=your_secret_key
CLOUDINARY_CLOUD_NAME=your_cloud_name
CLOUDINARY_API_KEY=your_api_key
CLOUDINARY_API_SECRET=your_api_secret
```

### Frontend (.env)
```env
EXPO_PUBLIC_BACKEND_URL=http://YOUR_IP:8001
```

---

## 📖 API Documentation

### Authentication
- `POST /api/auth/register` - Create account
- `POST /api/auth/login` - Login
- `GET /api/auth/me` - Get current user

### Posts
- `GET /api/posts` - Get feed
- `POST /api/posts` - Create post
- `GET /api/posts/{id}` - Get single post
- `GET /api/posts/hashtag/{tag}` - Filter by hashtag
- `DELETE /api/posts/{id}` - Delete post

### Engagement
- `POST /api/posts/{id}/like` - Like post
- `DELETE /api/posts/{id}/like` - Unlike post
- `POST /api/posts/{id}/comments` - Add comment
- `GET /api/posts/{id}/comments` - Get comments

### Users
- `GET /api/users/{id}` - Get user profile
- `PUT /api/users/profile` - Update profile

---

## 🤝 Contributing

This is an MVP project. Feel free to:
- Report bugs
- Suggest features
- Submit pull requests

---

## 📄 License

MIT License - Feel free to use this project for learning and development!

---

## 👥 Credits

Built with ❤️ for anime fans everywhere.

**Design Philosophy:**
- Simple and fast
- Mobile-first
- Community-focused
- No clutter

---

## 🎮 Roadmap

- [x] Phase 1: Core social features (MVP) ✅
- [ ] Phase 2: Chat system
- [ ] Phase 3: Mini games
- [ ] Phase 4: Gamification
- [ ] Phase 5: Recommendations engine
- [ ] Phase 6: Watch parties

---

## 📞 Support

For issues or questions:
1. Check [LOCAL_DEVELOPMENT_GUIDE.md](LOCAL_DEVELOPMENT_GUIDE.md)
2. Review API documentation above
3. Check console logs for errors

---

## 🌟 Show Your Support

If you found this project helpful:
- ⭐ Star this repository
- 🍴 Fork it for your own projects
- 📱 Share with anime-loving friends!

---

**WeebHub** - Where anime fans connect 🎌

*"Because every anime deserves discussion!"*

---

Made with React Native + FastAPI + MongoDB + ❤️
