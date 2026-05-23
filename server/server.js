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

// Track online users: Map<ws, username>
const onlineClients = new Map();

function getOnlineUsers() {
  return Array.from(onlineClients.values()).filter(Boolean);
}

function broadcastPresence() {
  const payload = JSON.stringify({
    type: 'PRESENCE_UPDATE',
    payload: { onlineUsers: getOnlineUsers() }
  });
  wss.clients.forEach((client) => {
    if (client.readyState === WebSocket.OPEN) {
      client.send(payload);
    }
  });
}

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
  partner1Mood: { userName: "Christian Orlan Motas", emoji: "🥰", note: "Building BabiApp for Rogelyn! 💖", timestamp: new Date().toISOString() },
  partner2Mood: { userName: "Rogelyn Nepa", emoji: "🥺", note: "Waiting for my love 💑", timestamp: new Date().toISOString() },
  stickyNotes: [],
  coupleProfile: {
    partner1Name: "Christian Orlan Motas",
    partner2Name: "Rogelyn Nepa",
    partner1Avatar: "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?q=80&w=256",
    partner2Avatar: "https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=256",
    anniversaryDate: "2025-08-23T00:00:00.000Z",
    password: "password123"
  }
};

if (fs.existsSync(DATA_FILE)) {
  try {
    appState = JSON.parse(fs.readFileSync(DATA_FILE, 'utf8'));
    // Ensure names are updated in existing data.json for consistency
    appState.coupleProfile.partner1Name = "Christian Orlan Motas";
    appState.coupleProfile.partner2Name = "Rogelyn Nepa";
    appState.coupleProfile.partner1Avatar = "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?q=80&w=256";
    appState.coupleProfile.partner2Avatar = "https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=256";
    fs.writeFileSync(DATA_FILE, JSON.stringify(appState, null, 2));
    console.log("Loaded and updated existing state from data.json");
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
app.post('/login', (req, res) => {
  const { username, password } = req.body;
  if (!username || !password) {
    return res.status(400).json({ error: 'Username and password are required' });
  }

  const user1 = {
    name: "Christian Orlan Motas",
    username: "Nixchan19",
    password: "Crx1crx1",
    avatar: "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?q=80&w=256",
    isPartner1: true
  };

  const user2 = {
    name: "Rogelyn Nepa",
    username: "Jeje20",
    password: "Atejeje2005",
    avatar: "https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=256",
    isPartner1: false
  };

  let loggedInUser = null;
  let partnerUser = null;

  if (username.toLowerCase() === user1.username.toLowerCase() && password === user1.password) {
    loggedInUser = user1;
    partnerUser = user2;
  } else if (username.toLowerCase() === user2.username.toLowerCase() && password === user2.password) {
    loggedInUser = user2;
    partnerUser = user1;
  }

  if (loggedInUser) {
    res.json({
      name: loggedInUser.name,
      username: loggedInUser.username,
      avatar: loggedInUser.avatar,
      isPartner1: loggedInUser.isPartner1,
      partnerName: partnerUser.name,
      partnerAvatar: partnerUser.avatar
    });
  } else {
    res.status(401).json({ error: 'Invalid username or password' });
  }
});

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
  // Register slot (no username yet)
  onlineClients.set(ws, null);
  
  // 1. Send the initial sync state
  ws.send(JSON.stringify({
    type: 'SYNC_STATE',
    payload: appState
  }));

  // Send current presence immediately to new client
  ws.send(JSON.stringify({
    type: 'PRESENCE_UPDATE',
    payload: { onlineUsers: getOnlineUsers() }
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
        case 'DELETE_MESSAGE':
          appState.chatMessages = appState.chatMessages.filter(m => m.id !== action.payload.messageId);
          break;
        case 'CLEAR_CHAT':
          appState.chatMessages = [];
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
        case 'USER_IDENTIFY':
          // Client sends their username after login so we can track presence
          onlineClients.set(ws, action.payload.userName);
          console.log(`User identified: ${action.payload.userName}`);
          broadcastPresence();
          // Don't save or rebroadcast this action further
          saveState();
          return;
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
    const userName = onlineClients.get(ws);
    onlineClients.delete(ws);
    console.log(`Client disconnected: ${userName || 'unidentified'}`);
    broadcastPresence();
  });
});

server.listen(PORT, () => {
  console.log(`BabiApp backend listening on http://localhost:${PORT}`);
});
