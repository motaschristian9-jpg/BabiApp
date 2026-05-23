# Live Real-Time Sync & Photo Upload Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Transform BabiApp from a static, in-memory mock app into a live, real-time synced private couples space where partners can chat, upload real photos, share feed posts, react, and update moods instantly across separate devices.

**Architecture:**
A lightweight, self-contained local Node.js backend (Express + WebSockets) runs side-by-side with the Flutter web app. The server manages a persistent state in `data.json` and serves uploaded images from a local directory. The Flutter frontend uses `image_picker` to capture or select images, uploads them via HTTP POST, and uses real-time WebSockets to sync chats, feed posts, likes, comments, moods, sticky notes, and profiles seamlessly.

**Tech Stack:**
- **Frontend (Flutter):** `image_picker` (image acquisition), `http` (multipart image upload), `web_socket_channel` (real-time bidrectional sync).
- **Backend (Node.js):** `express` (static hosting & JSON API), `ws` (WebSocket gateway), `multer` (file uploads).

---

## User Review Required

> [!IMPORTANT]
> **No Cloud Services Required:** To ensure maximum privacy and instant setup without requiring you to create developer accounts or configure keys, this plan uses a **local backend server** that runs right on your computer. When you run both the server and the Flutter app, you can open the app in two separate browser windows (or on another device on your local Wi-Fi) to test the live chat and real-time feed updates immediately!

> [!TIP]
> **Graceful Offline Fallback:** If the backend server is not running, the Flutter app will automatically fall back to the offline in-memory mode, ensuring it never crashes and remains fully functional for offline development.

## Open Questions

> [!NOTE]
> 1. **Persistence Strategy:** Do you want the local Node.js server to persist data (e.g., posts, chats, notes) in a simple local JSON file (`server/data.json`), or would you prefer in-memory only persistence for testing? (Recommended: Local JSON persistence, included in this plan).
> 2. **Multi-device Testing:** Since the app is running in Chrome, we can easily test the real-time interaction by opening two separate tabs/windows. The active partner toggle in BabiApp already helps simulate both perspectives. Are you comfortable with testing this locally first?

---

## Proposed Changes

### [Backend Server Setup]

We will create a lightweight Express and WebSocket server in a new `server/` directory in your workspace.

#### [NEW] [package.json](file:///c:/Users/Dell/Documents/BabiApp/server/package.json)
```json
{
  "name": "babiapp-server",
  "version": "1.0.0",
  "description": "Lightweight real-time synchronization backend for BabiApp",
  "main": "server.js",
  "scripts": {
    "start": "node server.js"
  },
  "dependencies": {
    "cors": "^2.8.5",
    "express": "^4.19.2",
    "multer": "^1.4.5-lts.1",
    "ws": "^8.17.0"
  }
}
```

#### [NEW] [server.js](file:///c:/Users/Dell/Documents/BabiApp/server/server.js)
```javascript
const express = require('express');
const http = require('http');
const WebSocket = require('ws');
const cors = require('cors');
const multer = require('multer');
const path = require('path');
const fs = require('fs');

const app = express();
const server = http.createServer(app);
const wss = new WebSocket.Server({ server });

const PORT = process.env.PORT || 3000;
const DATA_FILE = path.join(__dirname, 'data.json');
const UPLOADS_DIR = path.join(__dirname, 'uploads');

// Ensure uploads folder exists
if (!fs.existsSync(UPLOADS_DIR)) {
  fs.mkdirSync(UPLOADS_DIR, { recursive: true });
}

app.use(cors());
app.use(express.json({ limit: '50mb' }));
app.use('/uploads', express.static(UPLOADS_DIR));

// Configure Multer for static file uploads
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, UPLOADS_DIR);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1e9);
    cb(null, uniqueSuffix + path.extname(file.originalname));
  }
});
const upload = multer({ storage });

// Load initial state
let appState = {
  posts: [],
  chatMessages: [],
  partner1Mood: { userName: "Alex", emoji: "🥰", note: "Building BabiApp for Chloe!", timestamp: new Date().toISOString() },
  partner2Mood: { userName: "Chloe", emoji: "🥺", note: "Craving warm cookies 🍪", timestamp: new Date().toISOString() },
  stickyNotes: [],
  coupleProfile: {
    partner1Name: "Alex",
    partner2Name: "Chloe",
    partner1Avatar: "https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=256",
    partner2Avatar: "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?q=80&w=256",
    anniversaryDate: "2025-08-23T00:00:00.000Z",
    password: "password123"
  }
};

if (fs.existsSync(DATA_FILE)) {
  try {
    appState = JSON.parse(fs.readFileSync(DATA_FILE, 'utf8'));
    console.log("Loaded existing state from data.json");
  } catch (err) {
    console.error("Error loading data.json, using default seed state", err);
  }
} else {
  // Save seed data immediately
  fs.writeFileSync(DATA_FILE, JSON.stringify(appState, null, 2));
}

function saveState() {
  fs.writeFileSync(DATA_FILE, JSON.stringify(appState, null, 2));
}

// REST Endpoints
app.post('/upload', upload.single('image'), (req, res) => {
  if (!req.file) {
    return res.status(400).json({ error: 'No image file uploaded' });
  }
  const fileUrl = `http://localhost:${PORT}/uploads/${req.file.filename}`;
  res.json({ imageUrl: fileUrl });
});

// WebSocket Sync Actions Handler
wss.on('connection', (ws) => {
  console.log('Client connected to real-time gateway');
  
  // 1. Send the initial sync state
  ws.send(JSON.stringify({
    type: 'SYNC_STATE',
    payload: appState
  }));

  // 2. Listen for mutations
  ws.on('message', (message) => {
    try {
      const action = JSON.parse(message);
      console.log('Received action:', action.type);
      
      switch (action.type) {
        case 'CREATE_POST':
          appState.posts.push(action.payload);
          break;
        case 'TOGGLE_LIKE':
          const postIndex = appState.posts.findIndex(p => p.id === action.payload.postId);
          if (postIndex !== -1) {
            const post = appState.posts[postIndex];
            if (!post.likes) post.likes = [];
            const user = action.payload.userName;
            if (post.likes.includes(user)) {
              post.likes = post.likes.filter(name => name !== user);
            } else {
              post.likes.push(user);
            }
          }
          break;
        case 'ADD_COMMENT':
          const pIndex = appState.posts.findIndex(p => p.id === action.payload.postId);
          if (pIndex !== -1) {
            const post = appState.posts[pIndex];
            if (!post.comments) post.comments = [];
            post.comments.push(action.payload.comment);
          }
          break;
        case 'SEND_MESSAGE':
          appState.chatMessages.push(action.payload);
          break;
        case 'REACT_MESSAGE':
          const msgIndex = appState.chatMessages.findIndex(m => m.id === action.payload.messageId);
          if (msgIndex !== -1) {
            const msg = appState.chatMessages[msgIndex];
            msg.reaction = msg.reaction === action.payload.emoji ? null : action.payload.emoji;
          }
          break;
        case 'UPDATE_MOOD':
          if (action.payload.userName === appState.coupleProfile.partner1Name) {
            appState.partner1Mood = action.payload;
          } else {
            appState.partner2Mood = action.payload;
          }
          break;
        case 'ADD_NOTE':
          appState.stickyNotes.push(action.payload);
          break;
        case 'UPDATE_NOTE':
          const noteIdx = appState.stickyNotes.findIndex(n => n.id === action.payload.id);
          if (noteIdx !== -1) {
            appState.stickyNotes[noteIdx].content = action.payload.content;
            appState.stickyNotes[noteIdx].timestamp = action.payload.timestamp;
          }
          break;
        case 'DELETE_NOTE':
          appState.stickyNotes = appState.stickyNotes.filter(n => n.id !== action.payload.id);
          break;
        case 'UPDATE_PROFILE':
          appState.coupleProfile = { ...appState.coupleProfile, ...action.payload };
          break;
        default:
          console.warn('Unknown action type:', action.type);
      }
      
      saveState();
      
      // Broadcast mutation to all connected clients
      wss.clients.forEach((client) => {
        if (client.readyState === WebSocket.OPEN) {
          client.send(JSON.stringify(action));
        }
      });
    } catch (err) {
      console.error('Error handling WebSocket message:', err);
    }
  });

  ws.on('close', () => {
    console.log('Client disconnected');
  });
});

server.listen(PORT, () => {
  console.log(`BabiApp backend listening on http://localhost:${PORT}`);
});
```

---

### [Flutter Frontend Upgrades]

We will modify `pubspec.yaml` to add network and image processing dependencies, and then wire up `AppState` to coordinate both offline state and live synchronization.

#### [MODIFY] [pubspec.yaml](file:///c:/Users/Dell/Documents/BabiApp/pubspec.yaml)
*Adding packages:*
```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.6
  device_preview: ^1.2.0
  image_picker: ^1.1.2
  web_socket_channel: ^3.0.1
  http: ^1.2.2
```

#### [MODIFY] [lib/data/models.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/data/models.dart)
*Add JSON serialization helpers to enable network transfers:*
- Add `fromJson` and `toJson` methods to `CoupleProfile`, `Comment`, `Post`, `ChatMessage`, `Mood`, and `StickyNote` classes so they can easily map to backend payloads.

#### [MODIFY] [lib/data/app_state.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/data/app_state.dart)
*Rewrite `AppState` to include real-time WebSocket connection logic, graceful offline error handling, API photo uploading, and action synchronization:*
- Initialize connection to `ws://localhost:3000` inside constructor.
- Re-try connection automatically on disconnect.
- Update mutations (`createPost`, `toggleLike`, `addComment`, `sendChatMessage`, `updateMood`, `addStickyNote`, etc.) to broadcast JSON payloads via WebSocket when online, while updating the local UI immediately.
- Integrate the REST upload endpoint (`http://localhost:3000/upload`) for transferring captured local photos to the static backend server before saving posts or sending pictures in chat.

#### [MODIFY] [lib/presentation/feed_tab.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/presentation/feed_tab.dart)
- Integrate `ImagePicker` inside `_showPhotoSelectorSheet()`.
- Add an option to select "Pick from Gallery" or "Take Photo" alongside the predefined presets.
- When an image is picked, show a loading spinner, upload the image bytes asynchronously to the backend `/upload` server, and show the uploaded image as a preview before sharing.

#### [MODIFY] [lib/presentation/chat_tab.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/presentation/chat_tab.dart)
- Integrate `ImagePicker` inside the chat attachment bottom sheet.
- Allow camera capture or file picking.
- Instantly upload the picked image and send it as a real-time message bubble.

---

## Verification Plan

### Automated Verification
We will run `flutter pub get` and verify compilation success:
`flutter run -d chrome`

### Manual Verification
1. **Server Bootup:** Spin up the Node.js server inside a separate background task.
   - Run: `cd server && npm install && npm start`
2. **Launch Frontend:** Open BabiApp in Chrome.
3. **Multiplayer Sync Test:** Open a second, incognito Chrome browser window at the same local host address (e.g. `http://localhost:52424`).
   - Use the active profile switch in the second window to make it Chloe's view, keeping the first window on Alex's view.
   - Send chat messages from Alex. Verify they appear instantly in real-time in Chloe's window!
   - React to a chat message and verify the reaction updates on the other window.
   - Set a new mood note and verify the partner's status changes instantly.
   - Create a post, like it, comment on it, and verify the feed changes reflect immediately.
4. **Photo Upload Test:** Click "Add Photo" -> pick a local image file -> Share Memory. Check that the image is successfully uploaded to the `server/uploads` directory and renders fully on both client browsers!
