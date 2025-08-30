# Capstone App Backend

This is the Node.js/Express backend for the Capstone App with MongoDB integration.

## Setup Instructions

1. **Install MongoDB** on your laptop if not already installed
   - Download from: https://www.mongodb.com/try/download/community
   - Start MongoDB service

2. **Install Dependencies**
   ```bash
   cd backend
   npm install
   ```

3. **Start the Server**
   ```bash
   npm start
   ```
   or for development with auto-restart:
   ```bash
   npm run dev
   ```

4. **API Endpoints**
   - `POST /api/register` - Register new user
   - `POST /api/login` - Login user
   - `GET /api/profile` - Get user profile (protected)
   - `GET /api/health` - Health check

5. **Environment Variables**
   Create a `.env` file in the backend directory:
   ```
   PORT=3000
   MONGODB_URI=mongodb://localhost:27017/capstone_app
   JWT_SECRET=your-secret-key-change-this-in-production
   ```

## Database Schema

Users collection:
- name (String, required)
- email (String, required, unique)
- password (String, required, hashed)
- createdAt (Date, auto-generated)

## Security Features

- Password hashing with bcrypt
- JWT token authentication
- Email uniqueness validation
- CORS enabled for Flutter app 