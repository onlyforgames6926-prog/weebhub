import React from 'react';
import { AuthProvider } from '../src/contexts/AuthContext';
import Navigation from '../src/navigation';

export default function Index() {
  return (
    <AuthProvider>
      <Navigation />
    </AuthProvider>
  );
}
