export interface User {
  id: string;
  email: string;
  username: string;
  bio?: string;
  profile_picture?: string;
  favorite_anime?: string[];
  created_at: string;
}

export interface Post {
  id: string;
  user_id: string;
  username: string;
  user_profile_picture?: string;
  text: string;
  image_url?: string;
  hashtags: string[];
  like_count: number;
  comment_count: number;
  created_at: string;
  is_liked: boolean;
}

export interface Comment {
  id: string;
  post_id: string;
  user_id: string;
  username: string;
  user_profile_picture?: string;
  text: string;
  created_at: string;
}

export interface AuthResponse {
  access_token: string;
  token_type: string;
}
