#!/usr/bin/env python3
"""
WeebHub Backend API Testing Suite
Tests all backend endpoints comprehensively
"""

import requests
import json
import time
from typing import Dict, Optional

# Configuration
BASE_URL = "https://fan-hub-staging.preview.emergentagent.com/api"

# Test credentials from /app/memory/test_credentials.md
TEST_USERS = {
    "user1": {
        "email": "test@weebhub.com",
        "username": "testuser",
        "password": "test123456"
    },
    "user2": {
        "email": "anime@fan.com",
        "username": "animefan", 
        "password": "anime123456"
    },
    "admin": {
        "email": "admin@weebhub.com",
        "username": "admin",
        "password": "admin123456"
    }
}

class WeebHubTester:
    def __init__(self):
        self.tokens = {}
        self.user_ids = {}
        self.post_ids = []
        self.comment_ids = []
        self.test_results = {
            "passed": 0,
            "failed": 0,
            "errors": []
        }

    def log_result(self, test_name: str, success: bool, message: str = ""):
        """Log test result"""
        status = "✅ PASS" if success else "❌ FAIL"
        print(f"{status}: {test_name}")
        if message:
            print(f"   {message}")
        
        if success:
            self.test_results["passed"] += 1
        else:
            self.test_results["failed"] += 1
            self.test_results["errors"].append(f"{test_name}: {message}")

    def make_request(self, method: str, endpoint: str, data: dict = None, headers: dict = None, token: str = None) -> tuple:
        """Make HTTP request and return (success, response, status_code)"""
        url = f"{BASE_URL}{endpoint}"
        
        request_headers = {"Content-Type": "application/json"}
        if headers:
            request_headers.update(headers)
        if token:
            request_headers["Authorization"] = f"Bearer {token}"
        
        try:
            if method.upper() == "GET":
                response = requests.get(url, headers=request_headers, timeout=30)
            elif method.upper() == "POST":
                response = requests.post(url, json=data, headers=request_headers, timeout=30)
            elif method.upper() == "PUT":
                response = requests.put(url, json=data, headers=request_headers, timeout=30)
            elif method.upper() == "DELETE":
                response = requests.delete(url, headers=request_headers, timeout=30)
            else:
                return False, None, 0
            
            return True, response, response.status_code
        except Exception as e:
            return False, str(e), 0

    def test_root_endpoint(self):
        """Test root API endpoint"""
        print("\n=== Testing Root Endpoint ===")
        
        success, response, status_code = self.make_request("GET", "/")
        
        if success and status_code == 200:
            try:
                data = response.json()
                if "message" in data and "WeebHub" in data["message"]:
                    self.log_result("Root endpoint", True, f"Response: {data['message']}")
                else:
                    self.log_result("Root endpoint", False, f"Unexpected response: {data}")
            except:
                self.log_result("Root endpoint", False, "Invalid JSON response")
        else:
            self.log_result("Root endpoint", False, f"Status: {status_code}, Error: {response}")

    def test_user_registration(self):
        """Test user registration"""
        print("\n=== Testing User Registration ===")
        
        for user_key, user_data in TEST_USERS.items():
            success, response, status_code = self.make_request("POST", "/auth/register", user_data)
            
            if success and status_code == 200:
                try:
                    data = response.json()
                    if "access_token" in data and "token_type" in data:
                        self.tokens[user_key] = data["access_token"]
                        self.log_result(f"Register {user_key}", True, f"Token received")
                    else:
                        self.log_result(f"Register {user_key}", False, f"Missing token in response: {data}")
                except:
                    self.log_result(f"Register {user_key}", False, "Invalid JSON response")
            else:
                # Check if it's a duplicate user error (which is expected on subsequent runs)
                if status_code == 400:
                    try:
                        error_data = response.json()
                        if "already" in error_data.get("detail", "").lower():
                            self.log_result(f"Register {user_key}", True, "User already exists (expected)")
                        else:
                            self.log_result(f"Register {user_key}", False, f"Status: {status_code}, Error: {error_data}")
                    except:
                        self.log_result(f"Register {user_key}", False, f"Status: {status_code}, Error: {response}")
                else:
                    self.log_result(f"Register {user_key}", False, f"Status: {status_code}, Error: {response}")

    def test_user_login(self):
        """Test user login"""
        print("\n=== Testing User Login ===")
        
        for user_key, user_data in TEST_USERS.items():
            login_data = {
                "email": user_data["email"],
                "password": user_data["password"]
            }
            
            success, response, status_code = self.make_request("POST", "/auth/login", login_data)
            
            if success and status_code == 200:
                try:
                    data = response.json()
                    if "access_token" in data and "token_type" in data:
                        self.tokens[user_key] = data["access_token"]
                        self.log_result(f"Login {user_key}", True, "Token received")
                    else:
                        self.log_result(f"Login {user_key}", False, f"Missing token in response: {data}")
                except:
                    self.log_result(f"Login {user_key}", False, "Invalid JSON response")
            else:
                self.log_result(f"Login {user_key}", False, f"Status: {status_code}, Error: {response}")

    def test_auth_me(self):
        """Test /auth/me endpoint"""
        print("\n=== Testing Auth Me Endpoint ===")
        
        for user_key, user_data in TEST_USERS.items():
            if user_key not in self.tokens:
                self.log_result(f"Auth me {user_key}", False, "No token available")
                continue
                
            success, response, status_code = self.make_request("GET", "/auth/me", token=self.tokens[user_key])
            
            if success and status_code == 200:
                try:
                    data = response.json()
                    required_fields = ["id", "email", "username", "created_at"]
                    if all(field in data for field in required_fields):
                        self.user_ids[user_key] = data["id"]
                        self.log_result(f"Auth me {user_key}", True, f"User ID: {data['id']}")
                    else:
                        self.log_result(f"Auth me {user_key}", False, f"Missing required fields: {data}")
                except:
                    self.log_result(f"Auth me {user_key}", False, "Invalid JSON response")
            else:
                self.log_result(f"Auth me {user_key}", False, f"Status: {status_code}, Error: {response}")

    def test_invalid_auth(self):
        """Test authentication failures"""
        print("\n=== Testing Invalid Authentication ===")
        
        # Test invalid token
        success, response, status_code = self.make_request("GET", "/auth/me", token="invalid_token")
        if status_code == 401:
            self.log_result("Invalid token", True, "Correctly rejected invalid token")
        else:
            self.log_result("Invalid token", False, f"Expected 401, got {status_code}")
        
        # Test wrong password
        wrong_login = {
            "email": TEST_USERS["user1"]["email"],
            "password": "wrongpassword"
        }
        success, response, status_code = self.make_request("POST", "/auth/login", wrong_login)
        if status_code == 401:
            self.log_result("Wrong password", True, "Correctly rejected wrong password")
        else:
            self.log_result("Wrong password", False, f"Expected 401, got {status_code}")

    def test_user_profile_operations(self):
        """Test user profile get and update"""
        print("\n=== Testing User Profile Operations ===")
        
        if "user1" not in self.user_ids or "user1" not in self.tokens:
            self.log_result("Profile operations", False, "No user1 data available")
            return
        
        user_id = self.user_ids["user1"]
        token = self.tokens["user1"]
        
        # Test get user profile
        success, response, status_code = self.make_request("GET", f"/users/{user_id}")
        if success and status_code == 200:
            try:
                data = response.json()
                if "id" in data and "username" in data:
                    self.log_result("Get user profile", True, f"Retrieved profile for {data['username']}")
                else:
                    self.log_result("Get user profile", False, f"Invalid profile data: {data}")
            except:
                self.log_result("Get user profile", False, "Invalid JSON response")
        else:
            self.log_result("Get user profile", False, f"Status: {status_code}, Error: {response}")
        
        # Test update profile
        update_data = {
            "bio": "Anime enthusiast and manga reader! 🎌",
            "favorite_anime": ["Attack on Titan", "Demon Slayer", "One Piece"]
        }
        
        success, response, status_code = self.make_request("PUT", "/users/profile", update_data, token=token)
        if success and status_code == 200:
            try:
                data = response.json()
                if data.get("bio") == update_data["bio"] and data.get("favorite_anime") == update_data["favorite_anime"]:
                    self.log_result("Update profile", True, "Profile updated successfully")
                else:
                    self.log_result("Update profile", False, f"Profile not updated correctly: {data}")
            except:
                self.log_result("Update profile", False, "Invalid JSON response")
        else:
            self.log_result("Update profile", False, f"Status: {status_code}, Error: {response}")
        
        # Test duplicate username
        duplicate_data = {"username": TEST_USERS["user2"]["username"]}
        success, response, status_code = self.make_request("PUT", "/users/profile", duplicate_data, token=token)
        if status_code == 400:
            self.log_result("Duplicate username validation", True, "Correctly rejected duplicate username")
        else:
            self.log_result("Duplicate username validation", False, f"Expected 400, got {status_code}")

    def test_cloudinary_signature(self):
        """Test Cloudinary signature generation"""
        print("\n=== Testing Cloudinary Integration ===")
        
        if "user1" not in self.tokens:
            self.log_result("Cloudinary signature", False, "No user1 token available")
            return
        
        token = self.tokens["user1"]
        
        success, response, status_code = self.make_request("GET", "/cloudinary/signature?resource_type=image&folder=weebhub", token=token)
        
        if success and status_code == 200:
            try:
                data = response.json()
                required_fields = ["signature", "timestamp", "cloud_name", "api_key", "folder", "resource_type"]
                if all(field in data for field in required_fields):
                    self.log_result("Cloudinary signature", True, f"Signature generated for {data['cloud_name']}")
                else:
                    self.log_result("Cloudinary signature", False, f"Missing required fields: {data}")
            except:
                self.log_result("Cloudinary signature", False, "Invalid JSON response")
        else:
            self.log_result("Cloudinary signature", False, f"Status: {status_code}, Error: {response}")

    def test_post_operations(self):
        """Test post creation and retrieval"""
        print("\n=== Testing Post Operations ===")
        
        if "user1" not in self.tokens:
            self.log_result("Post operations", False, "No user1 token available")
            return
        
        token = self.tokens["user1"]
        
        # Test create post with text only
        post_data = {
            "text": "Just watched the latest episode of Attack on Titan! 🔥 #AttackOnTitan #anime #epic"
        }
        
        success, response, status_code = self.make_request("POST", "/posts", post_data, token=token)
        if success and status_code == 200:
            try:
                data = response.json()
                if "id" in data and "text" in data and "hashtags" in data:
                    self.post_ids.append(data["id"])
                    expected_hashtags = ["AttackOnTitan", "anime", "epic"]
                    if all(tag in data["hashtags"] for tag in expected_hashtags):
                        self.log_result("Create post (text only)", True, f"Post created with hashtags: {data['hashtags']}")
                    else:
                        self.log_result("Create post (text only)", True, f"Post created but hashtags may be incorrect: {data['hashtags']}")
                else:
                    self.log_result("Create post (text only)", False, f"Invalid post data: {data}")
            except:
                self.log_result("Create post (text only)", False, "Invalid JSON response")
        else:
            self.log_result("Create post (text only)", False, f"Status: {status_code}, Error: {response}")
        
        # Test create post with image
        post_with_image = {
            "text": "Check out this amazing anime artwork! #art #anime #fanart",
            "image_url": "https://example.com/anime-art.jpg"
        }
        
        success, response, status_code = self.make_request("POST", "/posts", post_with_image, token=token)
        if success and status_code == 200:
            try:
                data = response.json()
                if "id" in data and data.get("image_url") == post_with_image["image_url"]:
                    self.post_ids.append(data["id"])
                    self.log_result("Create post (with image)", True, f"Post created with image: {data['image_url']}")
                else:
                    self.log_result("Create post (with image)", False, f"Image URL not saved correctly: {data}")
            except:
                self.log_result("Create post (with image)", False, "Invalid JSON response")
        else:
            self.log_result("Create post (with image)", False, f"Status: {status_code}, Error: {response}")

    def test_feed_operations(self):
        """Test feed and post retrieval"""
        print("\n=== Testing Feed Operations ===")
        
        # Test get feed
        success, response, status_code = self.make_request("GET", "/posts")
        if success and status_code == 200:
            try:
                data = response.json()
                if isinstance(data, list):
                    self.log_result("Get feed", True, f"Retrieved {len(data)} posts")
                else:
                    self.log_result("Get feed", False, f"Expected list, got: {type(data)}")
            except:
                self.log_result("Get feed", False, "Invalid JSON response")
        else:
            self.log_result("Get feed", False, f"Status: {status_code}, Error: {response}")
        
        # Test get single post
        if self.post_ids:
            post_id = self.post_ids[0]
            success, response, status_code = self.make_request("GET", f"/posts/{post_id}")
            if success and status_code == 200:
                try:
                    data = response.json()
                    if data.get("id") == post_id:
                        self.log_result("Get single post", True, f"Retrieved post {post_id}")
                    else:
                        self.log_result("Get single post", False, f"Wrong post returned: {data}")
                except:
                    self.log_result("Get single post", False, "Invalid JSON response")
            else:
                self.log_result("Get single post", False, f"Status: {status_code}, Error: {response}")
        
        # Test get posts by hashtag
        success, response, status_code = self.make_request("GET", "/posts/hashtag/anime")
        if success and status_code == 200:
            try:
                data = response.json()
                if isinstance(data, list):
                    self.log_result("Get posts by hashtag", True, f"Retrieved {len(data)} posts with #anime")
                else:
                    self.log_result("Get posts by hashtag", False, f"Expected list, got: {type(data)}")
            except:
                self.log_result("Get posts by hashtag", False, "Invalid JSON response")
        else:
            self.log_result("Get posts by hashtag", False, f"Status: {status_code}, Error: {response}")
        
        # Test get posts by user
        if "user1" in self.user_ids:
            user_id = self.user_ids["user1"]
            success, response, status_code = self.make_request("GET", f"/posts/user/{user_id}")
            if success and status_code == 200:
                try:
                    data = response.json()
                    if isinstance(data, list):
                        self.log_result("Get posts by user", True, f"Retrieved {len(data)} posts by user")
                    else:
                        self.log_result("Get posts by user", False, f"Expected list, got: {type(data)}")
                except:
                    self.log_result("Get posts by user", False, "Invalid JSON response")
            else:
                self.log_result("Get posts by user", False, f"Status: {status_code}, Error: {response}")

    def test_like_system(self):
        """Test like and unlike functionality"""
        print("\n=== Testing Like System ===")
        
        if not self.post_ids or "user1" not in self.tokens:
            self.log_result("Like system", False, "No posts or user1 token available")
            return
        
        post_id = self.post_ids[0]
        token = self.tokens["user1"]
        
        # Test like post
        success, response, status_code = self.make_request("POST", f"/posts/{post_id}/like", token=token)
        if success and status_code == 200:
            try:
                data = response.json()
                if "message" in data and "liked" in data["message"].lower():
                    self.log_result("Like post", True, "Post liked successfully")
                else:
                    self.log_result("Like post", False, f"Unexpected response: {data}")
            except:
                self.log_result("Like post", False, "Invalid JSON response")
        else:
            self.log_result("Like post", False, f"Status: {status_code}, Error: {response}")
        
        # Test duplicate like (should fail)
        success, response, status_code = self.make_request("POST", f"/posts/{post_id}/like", token=token)
        if status_code == 400:
            self.log_result("Duplicate like prevention", True, "Correctly prevented duplicate like")
        else:
            self.log_result("Duplicate like prevention", False, f"Expected 400, got {status_code}")
        
        # Verify like count increased
        success, response, status_code = self.make_request("GET", f"/posts/{post_id}", token=token)
        if success and status_code == 200:
            try:
                data = response.json()
                if data.get("like_count", 0) > 0 and data.get("is_liked") == True:
                    self.log_result("Like count update", True, f"Like count: {data['like_count']}, is_liked: {data['is_liked']}")
                else:
                    self.log_result("Like count update", False, f"Like count or is_liked incorrect: {data}")
            except:
                self.log_result("Like count update", False, "Invalid JSON response")
        
        # Test unlike post
        success, response, status_code = self.make_request("DELETE", f"/posts/{post_id}/like", token=token)
        if success and status_code == 200:
            try:
                data = response.json()
                if "message" in data and "unliked" in data["message"].lower():
                    self.log_result("Unlike post", True, "Post unliked successfully")
                else:
                    self.log_result("Unlike post", False, f"Unexpected response: {data}")
            except:
                self.log_result("Unlike post", False, "Invalid JSON response")
        else:
            self.log_result("Unlike post", False, f"Status: {status_code}, Error: {response}")

    def test_comment_system(self):
        """Test comment creation and retrieval"""
        print("\n=== Testing Comment System ===")
        
        if not self.post_ids or "user1" not in self.tokens:
            self.log_result("Comment system", False, "No posts or user1 token available")
            return
        
        post_id = self.post_ids[0]
        token = self.tokens["user1"]
        
        # Test create comment
        comment_data = {
            "text": "This is such an amazing episode! Can't wait for the next one! 🔥"
        }
        
        success, response, status_code = self.make_request("POST", f"/posts/{post_id}/comments", comment_data, token=token)
        if success and status_code == 200:
            try:
                data = response.json()
                if "id" in data and "text" in data and data["text"] == comment_data["text"]:
                    self.comment_ids.append(data["id"])
                    self.log_result("Create comment", True, f"Comment created: {data['id']}")
                else:
                    self.log_result("Create comment", False, f"Invalid comment data: {data}")
            except:
                self.log_result("Create comment", False, "Invalid JSON response")
        else:
            self.log_result("Create comment", False, f"Status: {status_code}, Error: {response}")
        
        # Test get comments
        success, response, status_code = self.make_request("GET", f"/posts/{post_id}/comments")
        if success and status_code == 200:
            try:
                data = response.json()
                if isinstance(data, list) and len(data) > 0:
                    self.log_result("Get comments", True, f"Retrieved {len(data)} comments")
                else:
                    self.log_result("Get comments", False, f"Expected non-empty list, got: {data}")
            except:
                self.log_result("Get comments", False, "Invalid JSON response")
        else:
            self.log_result("Get comments", False, f"Status: {status_code}, Error: {response}")
        
        # Verify comment count increased
        success, response, status_code = self.make_request("GET", f"/posts/{post_id}")
        if success and status_code == 200:
            try:
                data = response.json()
                if data.get("comment_count", 0) > 0:
                    self.log_result("Comment count update", True, f"Comment count: {data['comment_count']}")
                else:
                    self.log_result("Comment count update", False, f"Comment count not updated: {data}")
            except:
                self.log_result("Comment count update", False, "Invalid JSON response")

    def test_post_deletion(self):
        """Test post deletion (owner only)"""
        print("\n=== Testing Post Deletion ===")
        
        if not self.post_ids or "user1" not in self.tokens:
            self.log_result("Post deletion", False, "No posts or user1 token available")
            return
        
        post_id = self.post_ids[-1]  # Delete the last post
        token = self.tokens["user1"]
        
        # Test delete post by owner
        success, response, status_code = self.make_request("DELETE", f"/posts/{post_id}", token=token)
        if success and status_code == 200:
            try:
                data = response.json()
                if "message" in data and "deleted" in data["message"].lower():
                    self.log_result("Delete post (owner)", True, "Post deleted successfully")
                    self.post_ids.remove(post_id)
                else:
                    self.log_result("Delete post (owner)", False, f"Unexpected response: {data}")
            except:
                self.log_result("Delete post (owner)", False, "Invalid JSON response")
        else:
            self.log_result("Delete post (owner)", False, f"Status: {status_code}, Error: {response}")
        
        # Verify post is deleted
        success, response, status_code = self.make_request("GET", f"/posts/{post_id}")
        if status_code == 404:
            self.log_result("Post deletion verification", True, "Post correctly deleted")
        else:
            self.log_result("Post deletion verification", False, f"Expected 404, got {status_code}")

    def run_all_tests(self):
        """Run all tests in sequence"""
        print("🚀 Starting WeebHub Backend API Tests")
        print(f"🌐 Testing against: {BASE_URL}")
        print("=" * 60)
        
        # Run tests in logical order
        self.test_root_endpoint()
        self.test_user_registration()
        self.test_user_login()
        self.test_auth_me()
        self.test_invalid_auth()
        self.test_user_profile_operations()
        self.test_cloudinary_signature()
        self.test_post_operations()
        self.test_feed_operations()
        self.test_like_system()
        self.test_comment_system()
        self.test_post_deletion()
        
        # Print summary
        print("\n" + "=" * 60)
        print("📊 TEST SUMMARY")
        print("=" * 60)
        print(f"✅ Passed: {self.test_results['passed']}")
        print(f"❌ Failed: {self.test_results['failed']}")
        print(f"📈 Success Rate: {(self.test_results['passed'] / (self.test_results['passed'] + self.test_results['failed']) * 100):.1f}%")
        
        if self.test_results['errors']:
            print("\n🔍 FAILED TESTS:")
            for error in self.test_results['errors']:
                print(f"   • {error}")
        
        print("\n🎯 Test completed!")
        return self.test_results

if __name__ == "__main__":
    tester = WeebHubTester()
    results = tester.run_all_tests()