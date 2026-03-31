import axios from 'axios';
import AsyncStorage from '@react-native-async-storage/async-storage';
import { User, Post, Comment, AuthResponse } from '../types';

const EXPO_PUBLIC_BACKEND_URL = process.env.EXPO_PUBLIC_BACKEND_URL;

const api = axios.create({
  baseURL: `${EXPO_PUBLIC_BACKEND_URL}/api`,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Request interceptor to add auth token
api.interceptors.request.use(
  async (config) => {
    const token = await AsyncStorage.getItem('token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => {
    return Promise.reject(error);
  }
);

// Auth API
export const authAPI = {
  register: async (email: string, username: string, password: string): Promise<AuthResponse> => {
    const response = await api.post('/auth/register', { email, username, password });
    return response.data;
  },
  login: async (email: string, password: string): Promise<AuthResponse> => {
    const response = await api.post('/auth/login', { email, password });
    return response.data;
  },
  getMe: async (): Promise<User> => {
    const response = await api.get('/auth/me');
    return response.data;
  },
};

// User API
export const userAPI = {
  getUser: async (userId: string): Promise<User> => {
    const response = await api.get(`/users/${userId}`);
    return response.data;
  },
  updateProfile: async (data: {
    username?: string;
    bio?: string;
    profile_picture?: string;
    favorite_anime?: string[];
  }): Promise<User> => {
    const response = await api.put('/users/profile', data);
    return response.data;
  },
};

// Cloudinary API
export const cloudinaryAPI = {
  getSignature: async (): Promise<any> => {
    const response = await api.get('/cloudinary/signature');
    return response.data;
  },
  uploadImage: async (uri: string): Promise<string> => {
    const signature = await cloudinaryAPI.getSignature();
    
    const formData = new FormData();
    formData.append('file', {
      uri,
      type: 'image/jpeg',
      name: 'photo.jpg',
    } as any);
    formData.append('api_key', signature.api_key);
    formData.append('timestamp', signature.timestamp.toString());
    formData.append('signature', signature.signature);
    formData.append('folder', signature.folder);
    
    const uploadResponse = await axios.post(
      `https://api.cloudinary.com/v1_1/${signature.cloud_name}/image/upload`,
      formData,
      {
        headers: {
          'Content-Type': 'multipart/form-data',
        },
      }
    );
    
    return uploadResponse.data.secure_url;
  },
};

// Post API
export const postAPI = {
  createPost: async (text: string, image_url?: string): Promise<Post> => {
    const response = await api.post('/posts', { text, image_url });
    return response.data;
  },
  getPosts: async (skip: number = 0, limit: number = 20): Promise<Post[]> => {
    const response = await api.get('/posts', { params: { skip, limit } });
    return response.data;
  },
  getPost: async (postId: string): Promise<Post> => {
    const response = await api.get(`/posts/${postId}`);
    return response.data;
  },
  getPostsByHashtag: async (tag: string, skip: number = 0, limit: number = 20): Promise<Post[]> => {
    const response = await api.get(`/posts/hashtag/${tag}`, { params: { skip, limit } });
    return response.data;
  },
  getUserPosts: async (userId: string, skip: number = 0, limit: number = 20): Promise<Post[]> => {
    const response = await api.get(`/posts/user/${userId}`, { params: { skip, limit } });
    return response.data;
  },
  deletePost: async (postId: string): Promise<void> => {
    await api.delete(`/posts/${postId}`);
  },
  likePost: async (postId: string): Promise<void> => {
    await api.post(`/posts/${postId}/like`);
  },
  unlikePost: async (postId: string): Promise<void> => {
    await api.delete(`/posts/${postId}/like`);
  },
};

// Comment API
export const commentAPI = {
  createComment: async (postId: string, text: string): Promise<Comment> => {
    const response = await api.post(`/posts/${postId}/comments`, { text });
    return response.data;
  },
  getComments: async (postId: string, skip: number = 0, limit: number = 50): Promise<Comment[]> => {
    const response = await api.get(`/posts/${postId}/comments`, { params: { skip, limit } });
    return response.data;
  },
};

export default api;
