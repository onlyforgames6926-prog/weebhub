#!/bin/bash

# WeebHub Project Generator
# This script creates the complete WeebHub anime social app project
# Usage: bash create_weebhub_project.sh

echo "🎌 Creating WeebHub Project..."
echo ""

# Create project root directory
PROJECT_DIR="weebhub"
mkdir -p "$PROJECT_DIR"
cd "$PROJECT_DIR"

echo "✅ Created project directory: $PROJECT_DIR"

# ==========================================
# CREATE FOLDER STRUCTURE
# ==========================================

echo "📁 Creating folder structure..."

mkdir -p backend
mkdir -p frontend/app
mkdir -p frontend/src/components
mkdir -p frontend/src/contexts
mkdir -p frontend/src/navigation
mkdir -p frontend/src/screens
mkdir -p frontend/src/services
mkdir -p frontend/src/types
mkdir -p frontend/assets/images
mkdir -p memory

echo "✅ Folder structure created"

# ==========================================
# BACKEND FILES
# ==========================================

echo "🐍 Creating backend files..."

# backend/server.py
cat > backend/server.py << 'ENDOFFILE'
from fastapi import FastAPI, APIRouter, HTTPException, Depends, status, File, UploadFile, Query
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from dotenv import load_dotenv
from starlette.middleware.cors import CORSMiddleware
from motor.motor_asyncio import AsyncIOMotorClient
from pydantic import BaseModel, Field, EmailStr
from typing import List, Optional
from datetime import datetime, timedelta
from passlib.context import CryptContext
from jose import JWTError, jwt
import cloudinary
import cloudinary.uploader
import cloudinary.utils
import os
import logging
import time
import re
from pathlib import Path
from bson import ObjectId

ROOT_DIR = Path(__file__).parent
load_dotenv(ROOT_DIR / '.env')

# MongoDB connection
mongo_url = os.environ['MONGO_URL']
client = AsyncIOMotorClient(mongo_url)
db = client[os.environ['DB_NAME']]

# JWT Configuration
JWT_SECRET_KEY = os.getenv("JWT_SECRET_KEY")
JWT_ALGORITHM = os.getenv("JWT_ALGORITHM", "HS256")
JWT_ACCESS_TOKEN_EXPIRE_MINUTES = int(os.getenv("JWT_ACCESS_TOKEN_EXPIRE_MINUTES", 10080))

# Password hashing
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

# Cloudinary configuration
cloudinary.config(
    cloud_name=os.getenv("CLOUDINARY_CLOUD_NAME"),
    api_key=os.getenv("CLOUDINARY_API_KEY"),
    api_secret=os.getenv("CLOUDINARY_API_SECRET"),
    secure=True
)

# Security
security = HTTPBearer()

# Create the main app
app = FastAPI()

# Create a router with the /api prefix
api_router = APIRouter(prefix="/api")

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)


# ============= MODELS =============

class UserBase(BaseModel):
    email: EmailStr
    username: str

class UserCreate(UserBase):
    password: str

class UserUpdate(BaseModel):
    username: Optional[str] = None
    bio: Optional[str] = None
    profile_picture: Optional[str] = None
    favorite_anime: Optional[List[str]] = None

class User(UserBase):
    id: str
    bio: Optional[str] = None
    profile_picture: Optional[str] = None
    favorite_anime: Optional[List[str]] = []
    created_at: datetime

class UserLogin(BaseModel):
    email: EmailStr
    password: str

class Token(BaseModel):
    access_token: str
    token_type: str

class PostCreate(BaseModel):
    text: str
    image_url: Optional[str] = None

class Post(BaseModel):
    id: str
    user_id: str
    username: str
    user_profile_picture: Optional[str] = None
    text: str
    image_url: Optional[str] = None
    hashtags: List[str] = []
    like_count: int = 0
    comment_count: int = 0
    created_at: datetime
    is_liked: bool = False

class CommentCreate(BaseModel):
    text: str

class Comment(BaseModel):
    id: str
    post_id: str
    user_id: str
    username: str
    user_profile_picture: Optional[str] = None
    text: str
    created_at: datetime

class CloudinarySignature(BaseModel):
    signature: str
    timestamp: int
    cloud_name: str
    api_key: str
    folder: str
    resource_type: str


# ============= HELPER FUNCTIONS =============

def hash_password(password: str) -> str:
    return pwd_context.hash(password)

def verify_password(plain_password: str, hashed_password: str) -> bool:
    return pwd_context.verify(plain_password, hashed_password)

def create_access_token(data: dict) -> str:
    to_encode = data.copy()
    expire = datetime.utcnow() + timedelta(minutes=JWT_ACCESS_TOKEN_EXPIRE_MINUTES)
    to_encode.update({"exp": expire})
    encoded_jwt = jwt.encode(to_encode, JWT_SECRET_KEY, algorithm=JWT_ALGORITHM)
    return encoded_jwt

async def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(security)) -> dict:
    try:
        token = credentials.credentials
        payload = jwt.decode(token, JWT_SECRET_KEY, algorithms=[JWT_ALGORITHM])
        user_id: str = payload.get("sub")
        if user_id is None:
            raise HTTPException(status_code=401, detail="Invalid authentication credentials")
        
        user = await db.users.find_one({"_id": ObjectId(user_id)})
        if user is None:
            raise HTTPException(status_code=401, detail="User not found")
        
        return user
    except JWTError:
        raise HTTPException(status_code=401, detail="Invalid authentication credentials")

async def get_current_user_optional(credentials: Optional[HTTPAuthorizationCredentials] = Depends(HTTPBearer(auto_error=False))) -> Optional[dict]:
    if credentials is None:
        return None
    try:
        token = credentials.credentials
        payload = jwt.decode(token, JWT_SECRET_KEY, algorithms=[JWT_ALGORITHM])
        user_id: str = payload.get("sub")
        if user_id is None:
            return None
        
        user = await db.users.find_one({"_id": ObjectId(user_id)})
        return user
    except JWTError:
        return None

def extract_hashtags(text: str) -> List[str]:
    """Extract hashtags from text"""
    hashtag_pattern = r'#(\w+)'
    hashtags = re.findall(hashtag_pattern, text)
    return list(set(hashtags))


# ============= AUTH ENDPOINTS =============

@api_router.post("/auth/register", response_model=Token)
async def register(user_data: UserCreate):
    existing_user = await db.users.find_one({"email": user_data.email})
    if existing_user:
        raise HTTPException(status_code=400, detail="Email already registered")
    
    existing_username = await db.users.find_one({"username": user_data.username})
    if existing_username:
        raise HTTPException(status_code=400, detail="Username already taken")
    
    hashed_password = hash_password(user_data.password)
    user_dict = {
        "email": user_data.email,
        "username": user_data.username,
        "password": hashed_password,
        "bio": "",
        "profile_picture": "",
        "favorite_anime": [],
        "created_at": datetime.utcnow()
    }
    
    result = await db.users.insert_one(user_dict)
    user_id = str(result.inserted_id)
    access_token = create_access_token(data={"sub": user_id})
    
    return {"access_token": access_token, "token_type": "bearer"}

@api_router.post("/auth/login", response_model=Token)
async def login(user_data: UserLogin):
    user = await db.users.find_one({"email": user_data.email})
    if not user or not verify_password(user_data.password, user["password"]):
        raise HTTPException(status_code=401, detail="Invalid email or password")
    
    access_token = create_access_token(data={"sub": str(user["_id"])})
    return {"access_token": access_token, "token_type": "bearer"}

@api_router.get("/auth/me", response_model=User)
async def get_me(current_user: dict = Depends(get_current_user)):
    return User(
        id=str(current_user["_id"]),
        email=current_user["email"],
        username=current_user["username"],
        bio=current_user.get("bio", ""),
        profile_picture=current_user.get("profile_picture", ""),
        favorite_anime=current_user.get("favorite_anime", []),
        created_at=current_user["created_at"]
    )


# ============= USER ENDPOINTS =============

@api_router.get("/users/{user_id}", response_model=User)
async def get_user(user_id: str):
    try:
        user = await db.users.find_one({"_id": ObjectId(user_id)})
        if not user:
            raise HTTPException(status_code=404, detail="User not found")
        
        return User(
            id=str(user["_id"]),
            email=user["email"],
            username=user["username"],
            bio=user.get("bio", ""),
            profile_picture=user.get("profile_picture", ""),
            favorite_anime=user.get("favorite_anime", []),
            created_at=user["created_at"]
        )
    except Exception as e:
        raise HTTPException(status_code=404, detail="User not found")

@api_router.put("/users/profile", response_model=User)
async def update_profile(user_update: UserUpdate, current_user: dict = Depends(get_current_user)):
    update_data = {}
    
    if user_update.username is not None:
        existing = await db.users.find_one({
            "username": user_update.username,
            "_id": {"$ne": current_user["_id"]}
        })
        if existing:
            raise HTTPException(status_code=400, detail="Username already taken")
        update_data["username"] = user_update.username
    
    if user_update.bio is not None:
        update_data["bio"] = user_update.bio
    
    if user_update.profile_picture is not None:
        update_data["profile_picture"] = user_update.profile_picture
    
    if user_update.favorite_anime is not None:
        update_data["favorite_anime"] = user_update.favorite_anime
    
    if update_data:
        await db.users.update_one(
            {"_id": current_user["_id"]},
            {"$set": update_data}
        )
    
    updated_user = await db.users.find_one({"_id": current_user["_id"]})
    
    return User(
        id=str(updated_user["_id"]),
        email=updated_user["email"],
        username=updated_user["username"],
        bio=updated_user.get("bio", ""),
        profile_picture=updated_user.get("profile_picture", ""),
        favorite_anime=updated_user.get("favorite_anime", []),
        created_at=updated_user["created_at"]
    )


# ============= CLOUDINARY ENDPOINTS =============

@api_router.get("/cloudinary/signature", response_model=CloudinarySignature)
async def generate_cloudinary_signature(
    resource_type: str = Query("image", enum=["image", "video"]),
    folder: str = "weebhub",
    current_user: dict = Depends(get_current_user)
):
    ALLOWED_FOLDERS = ("weebhub/", "weebhub")
    if not folder.startswith(ALLOWED_FOLDERS) and folder not in ALLOWED_FOLDERS:
        raise HTTPException(status_code=400, detail="Invalid folder path")
    
    timestamp = int(time.time())
    params = {
        "timestamp": timestamp,
        "folder": folder,
        "resource_type": resource_type
    }
    
    signature = cloudinary.utils.api_sign_request(
        params,
        os.getenv("CLOUDINARY_API_SECRET")
    )
    
    return CloudinarySignature(
        signature=signature,
        timestamp=timestamp,
        cloud_name=os.getenv("CLOUDINARY_CLOUD_NAME"),
        api_key=os.getenv("CLOUDINARY_API_KEY"),
        folder=folder,
        resource_type=resource_type
    )


# ============= POST ENDPOINTS =============

@api_router.post("/posts", response_model=Post)
async def create_post(post_data: PostCreate, current_user: dict = Depends(get_current_user)):
    hashtags = extract_hashtags(post_data.text)
    
    post_dict = {
        "user_id": str(current_user["_id"]),
        "username": current_user["username"],
        "user_profile_picture": current_user.get("profile_picture", ""),
        "text": post_data.text,
        "image_url": post_data.image_url or "",
        "hashtags": hashtags,
        "like_count": 0,
        "comment_count": 0,
        "created_at": datetime.utcnow()
    }
    
    result = await db.posts.insert_one(post_dict)
    post_id = str(result.inserted_id)
    
    return Post(
        id=post_id,
        user_id=post_dict["user_id"],
        username=post_dict["username"],
        user_profile_picture=post_dict["user_profile_picture"],
        text=post_dict["text"],
        image_url=post_dict["image_url"],
        hashtags=post_dict["hashtags"],
        like_count=0,
        comment_count=0,
        created_at=post_dict["created_at"],
        is_liked=False
    )

@api_router.get("/posts", response_model=List[Post])
async def get_posts(
    skip: int = 0,
    limit: int = 20,
    current_user: Optional[dict] = Depends(get_current_user_optional)
):
    posts_cursor = db.posts.find().sort("created_at", -1).skip(skip).limit(limit)
    posts = await posts_cursor.to_list(length=limit)
    
    result = []
    for post in posts:
        post_id = str(post["_id"])
        
        is_liked = False
        if current_user:
            like = await db.likes.find_one({
                "post_id": post_id,
                "user_id": str(current_user["_id"])
            })
            is_liked = like is not None
        
        result.append(Post(
            id=post_id,
            user_id=post["user_id"],
            username=post["username"],
            user_profile_picture=post.get("user_profile_picture", ""),
            text=post["text"],
            image_url=post.get("image_url", ""),
            hashtags=post.get("hashtags", []),
            like_count=post.get("like_count", 0),
            comment_count=post.get("comment_count", 0),
            created_at=post["created_at"],
            is_liked=is_liked
        ))
    
    return result

@api_router.get("/posts/{post_id}", response_model=Post)
async def get_post(post_id: str, current_user: Optional[dict] = Depends(get_current_user_optional)):
    try:
        post = await db.posts.find_one({"_id": ObjectId(post_id)})
        if not post:
            raise HTTPException(status_code=404, detail="Post not found")
        
        is_liked = False
        if current_user:
            like = await db.likes.find_one({
                "post_id": post_id,
                "user_id": str(current_user["_id"])
            })
            is_liked = like is not None
        
        return Post(
            id=str(post["_id"]),
            user_id=post["user_id"],
            username=post["username"],
            user_profile_picture=post.get("user_profile_picture", ""),
            text=post["text"],
            image_url=post.get("image_url", ""),
            hashtags=post.get("hashtags", []),
            like_count=post.get("like_count", 0),
            comment_count=post.get("comment_count", 0),
            created_at=post["created_at"],
            is_liked=is_liked
        )
    except Exception as e:
        raise HTTPException(status_code=404, detail="Post not found")

@api_router.get("/posts/hashtag/{tag}", response_model=List[Post])
async def get_posts_by_hashtag(
    tag: str,
    skip: int = 0,
    limit: int = 20,
    current_user: Optional[dict] = Depends(get_current_user_optional)
):
    posts_cursor = db.posts.find({"hashtags": tag}).sort("created_at", -1).skip(skip).limit(limit)
    posts = await posts_cursor.to_list(length=limit)
    
    result = []
    for post in posts:
        post_id = str(post["_id"])
        
        is_liked = False
        if current_user:
            like = await db.likes.find_one({
                "post_id": post_id,
                "user_id": str(current_user["_id"])
            })
            is_liked = like is not None
        
        result.append(Post(
            id=post_id,
            user_id=post["user_id"],
            username=post["username"],
            user_profile_picture=post.get("user_profile_picture", ""),
            text=post["text"],
            image_url=post.get("image_url", ""),
            hashtags=post.get("hashtags", []),
            like_count=post.get("like_count", 0),
            comment_count=post.get("comment_count", 0),
            created_at=post["created_at"],
            is_liked=is_liked
        ))
    
    return result

@api_router.get("/posts/user/{user_id}", response_model=List[Post])
async def get_user_posts(
    user_id: str,
    skip: int = 0,
    limit: int = 20,
    current_user: Optional[dict] = Depends(get_current_user_optional)
):
    posts_cursor = db.posts.find({"user_id": user_id}).sort("created_at", -1).skip(skip).limit(limit)
    posts = await posts_cursor.to_list(length=limit)
    
    result = []
    for post in posts:
        post_id = str(post["_id"])
        
        is_liked = False
        if current_user:
            like = await db.likes.find_one({
                "post_id": post_id,
                "user_id": str(current_user["_id"])
            })
            is_liked = like is not None
        
        result.append(Post(
            id=post_id,
            user_id=post["user_id"],
            username=post["username"],
            user_profile_picture=post.get("user_profile_picture", ""),
            text=post["text"],
            image_url=post.get("image_url", ""),
            hashtags=post.get("hashtags", []),
            like_count=post.get("like_count", 0),
            comment_count=post.get("comment_count", 0),
            created_at=post["created_at"],
            is_liked=is_liked
        ))
    
    return result

@api_router.delete("/posts/{post_id}")
async def delete_post(post_id: str, current_user: dict = Depends(get_current_user)):
    try:
        post = await db.posts.find_one({"_id": ObjectId(post_id)})
        if not post:
            raise HTTPException(status_code=404, detail="Post not found")
        
        if post["user_id"] != str(current_user["_id"]):
            raise HTTPException(status_code=403, detail="Not authorized to delete this post")
        
        await db.posts.delete_one({"_id": ObjectId(post_id)})
        await db.likes.delete_many({"post_id": post_id})
        await db.comments.delete_many({"post_id": post_id})
        
        return {"message": "Post deleted successfully"}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail="Failed to delete post")


# ============= LIKE ENDPOINTS =============

@api_router.post("/posts/{post_id}/like")
async def like_post(post_id: str, current_user: dict = Depends(get_current_user)):
    try:
        post = await db.posts.find_one({"_id": ObjectId(post_id)})
        if not post:
            raise HTTPException(status_code=404, detail="Post not found")
        
        user_id = str(current_user["_id"])
        
        existing_like = await db.likes.find_one({
            "post_id": post_id,
            "user_id": user_id
        })
        
        if existing_like:
            raise HTTPException(status_code=400, detail="Post already liked")
        
        await db.likes.insert_one({
            "post_id": post_id,
            "user_id": user_id,
            "created_at": datetime.utcnow()
        })
        
        await db.posts.update_one(
            {"_id": ObjectId(post_id)},
            {"$inc": {"like_count": 1}}
        )
        
        return {"message": "Post liked successfully"}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail="Failed to like post")

@api_router.delete("/posts/{post_id}/like")
async def unlike_post(post_id: str, current_user: dict = Depends(get_current_user)):
    try:
        user_id = str(current_user["_id"])
        
        like = await db.likes.find_one({
            "post_id": post_id,
            "user_id": user_id
        })
        
        if not like:
            raise HTTPException(status_code=400, detail="Post not liked")
        
        await db.likes.delete_one({
            "post_id": post_id,
            "user_id": user_id
        })
        
        await db.posts.update_one(
            {"_id": ObjectId(post_id)},
            {"$inc": {"like_count": -1}}
        )
        
        return {"message": "Post unliked successfully"}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail="Failed to unlike post")


# ============= COMMENT ENDPOINTS =============

@api_router.post("/posts/{post_id}/comments", response_model=Comment)
async def create_comment(post_id: str, comment_data: CommentCreate, current_user: dict = Depends(get_current_user)):
    try:
        post = await db.posts.find_one({"_id": ObjectId(post_id)})
        if not post:
            raise HTTPException(status_code=404, detail="Post not found")
        
        comment_dict = {
            "post_id": post_id,
            "user_id": str(current_user["_id"]),
            "username": current_user["username"],
            "user_profile_picture": current_user.get("profile_picture", ""),
            "text": comment_data.text,
            "created_at": datetime.utcnow()
        }
        
        result = await db.comments.insert_one(comment_dict)
        comment_id = str(result.inserted_id)
        
        await db.posts.update_one(
            {"_id": ObjectId(post_id)},
            {"$inc": {"comment_count": 1}}
        )
        
        return Comment(
            id=comment_id,
            post_id=post_id,
            user_id=comment_dict["user_id"],
            username=comment_dict["username"],
            user_profile_picture=comment_dict["user_profile_picture"],
            text=comment_dict["text"],
            created_at=comment_dict["created_at"]
        )
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail="Failed to create comment")

@api_router.get("/posts/{post_id}/comments", response_model=List[Comment])
async def get_comments(post_id: str, skip: int = 0, limit: int = 50):
    comments_cursor = db.comments.find({"post_id": post_id}).sort("created_at", 1).skip(skip).limit(limit)
    comments = await comments_cursor.to_list(length=limit)
    
    result = []
    for comment in comments:
        result.append(Comment(
            id=str(comment["_id"]),
            post_id=comment["post_id"],
            user_id=comment["user_id"],
            username=comment["username"],
            user_profile_picture=comment.get("user_profile_picture", ""),
            text=comment["text"],
            created_at=comment["created_at"]
        ))
    
    return result


# ============= ROOT ENDPOINT =============

@api_router.get("/")
async def root():
    return {"message": "WeebHub API - Chat. Post. Play. Anime."}


# Include the router in the main app
app.include_router(api_router)

app.add_middleware(
    CORSMiddleware,
    allow_credentials=True,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.on_event("shutdown")
async def shutdown_db_client():
    client.close()
ENDOFFILE

# backend/requirements.txt
cat > backend/requirements.txt << 'ENDOFFILE'
fastapi==0.115.12
uvicorn[standard]==0.34.2
motor==3.7.0
pydantic[email]==2.10.6
python-dotenv==1.0.1
passlib[bcrypt]==1.7.4
python-jose[cryptography]==3.3.0
cloudinary==1.44.1
python-multipart==0.0.20
ENDOFFILE

# backend/.env
cat > backend/.env << 'ENDOFFILE'
MONGO_URL="mongodb://localhost:27017"
DB_NAME="weebhub_db"

# JWT Configuration
JWT_SECRET_KEY="weebhub_super_secret_key_change_in_production"
JWT_ALGORITHM="HS256"
JWT_ACCESS_TOKEN_EXPIRE_MINUTES=10080

# Cloudinary Configuration (UPDATE WITH YOUR CREDENTIALS)
CLOUDINARY_CLOUD_NAME="dqsy6r6cy"
CLOUDINARY_API_KEY="452923386428545"
CLOUDINARY_API_SECRET="0cf5G8ZULkIbO1DYZSazMrvUr7c"
ENDOFFILE

echo "✅ Backend files created"

# ==========================================
# FRONTEND FILES - Due to length, I'll create this in the next message
# ==========================================

echo "📱 Backend setup complete!"
echo ""
echo "⏳ Creating frontend files (this will take a moment)..."

# THIS SCRIPT IS TOO LARGE FOR ONE MESSAGE
# CONTINUING IN PART 2...

ENDOFFILE
<parameter name="overwrite">true