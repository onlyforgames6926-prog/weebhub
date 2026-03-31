import React from 'react';
import { View, Text, Image, TouchableOpacity, StyleSheet } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { Post } from '../types';

interface PostCardProps {
  post: Post;
  onLike: (postId: string) => void;
  onComment: (postId: string) => void;
  onHashtagPress: (hashtag: string) => void;
  onUserPress: (userId: string) => void;
}

const PostCard: React.FC<PostCardProps> = ({ post, onLike, onComment, onHashtagPress, onUserPress }) => {
  const formatTime = (dateString: string) => {
    const date = new Date(dateString);
    const now = new Date();
    const diff = now.getTime() - date.getTime();
    const hours = Math.floor(diff / (1000 * 60 * 60));
    const days = Math.floor(hours / 24);
    
    if (days > 0) return `${days}d ago`;
    if (hours > 0) return `${hours}h ago`;
    return 'Just now';
  };

  const renderTextWithHashtags = (text: string) => {
    const parts = text.split(/(#\w+)/);
    return (
      <Text style={styles.postText}>
        {parts.map((part, index) => {
          if (part.startsWith('#')) {
            return (
              <Text
                key={index}
                style={styles.hashtag}
                onPress={() => onHashtagPress(part.substring(1))}
              >
                {part}
              </Text>
            );
          }
          return <Text key={index}>{part}</Text>;
        })}
      </Text>
    );
  };

  return (
    <View style={styles.container}>
      {/* Header */}
      <TouchableOpacity style={styles.header} onPress={() => onUserPress(post.user_id)}>
        <View style={styles.avatar}>
          {post.user_profile_picture ? (
            <Image source={{ uri: post.user_profile_picture }} style={styles.avatarImage} />
          ) : (
            <Ionicons name="person-circle" size={40} color="#666" />
          )}
        </View>
        <View style={styles.headerInfo}>
          <Text style={styles.username}>{post.username}</Text>
          <Text style={styles.timestamp}>{formatTime(post.created_at)}</Text>
        </View>
      </TouchableOpacity>

      {/* Content */}
      <View style={styles.content}>
        {renderTextWithHashtags(post.text)}
        {post.image_url && (
          <Image source={{ uri: post.image_url }} style={styles.postImage} resizeMode="cover" />
        )}
      </View>

      {/* Actions */}
      <View style={styles.actions}>
        <TouchableOpacity style={styles.actionButton} onPress={() => onLike(post.id)}>
          <Ionicons
            name={post.is_liked ? 'heart' : 'heart-outline'}
            size={24}
            color={post.is_liked ? '#FF1493' : '#999'}
          />
          <Text style={styles.actionText}>{post.like_count}</Text>
        </TouchableOpacity>
        
        <TouchableOpacity style={styles.actionButton} onPress={() => onComment(post.id)}>
          <Ionicons name="chatbubble-outline" size={22} color="#999" />
          <Text style={styles.actionText}>{post.comment_count}</Text>
        </TouchableOpacity>
      </View>
    </View>
  );
};

const styles = StyleSheet.create({
  container: {
    backgroundColor: '#1a1a1a',
    marginBottom: 8,
    paddingVertical: 12,
    borderBottomWidth: 1,
    borderBottomColor: '#2a2a2a',
  },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 16,
    marginBottom: 12,
  },
  avatar: {
    marginRight: 12,
  },
  avatarImage: {
    width: 40,
    height: 40,
    borderRadius: 20,
  },
  headerInfo: {
    flex: 1,
  },
  username: {
    color: '#fff',
    fontSize: 16,
    fontWeight: '600',
  },
  timestamp: {
    color: '#666',
    fontSize: 13,
    marginTop: 2,
  },
  content: {
    paddingHorizontal: 16,
  },
  postText: {
    color: '#fff',
    fontSize: 15,
    lineHeight: 22,
    marginBottom: 12,
  },
  hashtag: {
    color: '#00bfff',
    fontWeight: '500',
  },
  postImage: {
    width: '100%',
    height: 300,
    borderRadius: 12,
    marginTop: 8,
  },
  actions: {
    flexDirection: 'row',
    paddingHorizontal: 16,
    paddingTop: 12,
    gap: 24,
  },
  actionButton: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
  },
  actionText: {
    color: '#999',
    fontSize: 14,
  },
});

export default PostCard;
