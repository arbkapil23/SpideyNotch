export interface ModuleData {
  id: string;
  title: string;
  subtitle: string;
  source: string;
  filename: string;
  accentColor: string;
  category: string;
  badge: string;
  description: string;
  features: string[];
  paths: {
    png: string;
    webp: string;
  };
  metrics?: {
    latency: string;
    engine: string;
    memory: string;
  };
}

export const SPIDEY_MODULES: ModuleData[] = [
  {
    id: 'spidey-ai',
    title: 'Spidey AI',
    subtitle: "Model selection",
    source: '01-spidey-ai.png',
    filename: 'spidey-ai',
    accentColor: '#E83345', // Spider Red
    category: 'Intelligence',
    badge: "Model selection",
    description: "Ask a question or attach a photo. Use on-device intelligence when available, or configure a cloud provider with your own key.",
    features: ["Photo attachments", "Provider selection"],
    paths: {
      png: '/desktop-screens/spidey-ai.png',
      webp: '/desktop-screens/spidey-ai.webp'
    }
  },
  {
    id: 'teleprompter',
    title: 'Camera Teleprompter',
    subtitle: "Script playback",
    source: '02-teleprompter.png',
    filename: 'teleprompter',
    accentColor: '#35C8F2', // Suit Cyan
    category: 'Broadcast',
    badge: "Script playback",
    description: "Place a script near the camera, then set a comfortable scrolling speed and type size before recording.",
    features: ["Adjustable scroll speed", "Eye-line guide"],
    paths: {
      png: '/desktop-screens/teleprompter.png',
      webp: '/desktop-screens/teleprompter.webp'
    }
  },
  {
    id: 'web-shelf',
    title: 'Web-Shelf',
    subtitle: "File transfers",
    source: '03-web-shelf.png',
    filename: 'web-shelf',
    accentColor: '#FFB800', // Amber Web
    category: 'Staging Vault',
    badge: "File transfers",
    description: "Stash files on the shelf, drag them out again, or copy them to a destination folder.",
    features: ["File drop targets", "Batch ZIP"],
    paths: {
      png: '/desktop-screens/web-shelf.png',
      webp: '/desktop-screens/web-shelf.webp'
    }
  },
  {
    id: 'web-reminders',
    title: 'Web Reminders',
    subtitle: "Apple Reminders",
    source: '04-web-reminders.png',
    filename: 'web-reminders',
    accentColor: '#FF5E3A', // Neon Orange
    category: 'Productivity',
    badge: "Apple Reminders",
    description: "Connect Apple Reminders to browse lists, add a due date, or mark a task complete.",
    features: ["Today and Scheduled filters", "Due dates and flags"],
    paths: {
      png: '/desktop-screens/web-reminders.png',
      webp: '/desktop-screens/web-reminders.webp'
    }
  },
  {
    id: 'apple-notes',
    title: 'Apple Notes',
    subtitle: "Notes and scratchpad",
    source: '05-apple-notes.png',
    filename: 'apple-notes',
    accentColor: '#F5A623', // Amber Gold
    category: 'Thought Capture',
    badge: "Notes and scratchpad",
    description: "Browse and edit Apple Notes after connecting, or use the separate scratchpad for a quick thought.",
    features: ["Note search", "Scratchpad"],
    paths: {
      png: '/desktop-screens/apple-notes.png',
      webp: '/desktop-screens/apple-notes.webp'
    }
  },
  {
    id: 'clipboard',
    title: 'Clipboard History',
    subtitle: "Text history",
    source: '06-clipboard.png',
    filename: 'clipboard',
    accentColor: '#A78BFA', // Spider Violet
    category: 'Memory Engine',
    badge: "Text history",
    description: "Search recently copied text, edit a snippet, or pin it for reuse.",
    features: ["Pinned snippets", "Copy and paste"],
    paths: {
      png: '/desktop-screens/clipboard.png',
      webp: '/desktop-screens/clipboard.webp'
    }
  },
  {
    id: 'multiverse-calendar',
    title: 'Multiverse Calendar',
    subtitle: "Local tasks",
    source: '07-multiverse-calendar.png',
    filename: 'multiverse-calendar',
    accentColor: '#35C8F2', // Suit Cyan
    category: 'Productivity',
    badge: "Local tasks",
    description: "Choose a date in the month grid to see or add a patrol task. Your quick-launch apps sit below the calendar.",
    features: ["Dated tasks", "Quick app launcher"],
    paths: {
      png: '/desktop-screens/multiverse-calendar.png',
      webp: '/desktop-screens/multiverse-calendar.webp'
    }
  },
  {
    id: 'focus-timer',
    title: 'Spider-Focus Timer',
    subtitle: "Focus sessions",
    source: '08-focus-timer.png',
    filename: 'focus-timer',
    accentColor: '#27E1A2', // Emerald Glow
    category: 'Focus Engine',
    badge: "Focus sessions",
    description: "Choose a preset or custom duration. Start a sprint and keep the countdown beside the notch while you work.",
    features: ["Compact countdown", "Session history"],
    paths: {
      png: '/desktop-screens/focus-timer.png',
      webp: '/desktop-screens/focus-timer.webp'
    }
  },
  {
    id: 'spider-beats',
    title: 'Spider-Beats',
    subtitle: "Playback and ambiance",
    source: '09-spider-beats.png',
    filename: 'spider-beats',
    accentColor: '#FF2A85', // Neon Pink
    category: 'Media Deck',
    badge: "Playback and ambiance",
    description: "Control supported media players or choose a Rain, Ocean, Forest or Cafe soundscape.",
    features: ["Playback controls", "Soundscape sleep timer"],
    paths: {
      png: '/desktop-screens/spider-beats.png',
      webp: '/desktop-screens/spider-beats.webp'
    }
  },
  {
    id: 'web-controls',
    title: 'Web Controls',
    subtitle: "System controls",
    source: '10-web-controls.png',
    filename: 'web-controls',
    accentColor: '#E83345', // Spider Red
    category: 'System Control',
    badge: "System controls",
    description: "Adjust output volume, keep the display awake, switch appearance or open the Screenshot utility.",
    features: ["Volume and mute", "Keep awake"],
    paths: {
      png: '/desktop-screens/web-controls.png',
      webp: '/desktop-screens/web-controls.webp'
    }
  },
  {
    id: 'mask-glance',
    title: 'Mask Glance',
    subtitle: "Camera preview",
    source: '11-mask-glance.png',
    filename: 'mask-glance',
    accentColor: '#00D2FF', // Electric Blue
    category: 'Vision HUD',
    badge: "Camera preview",
    description: "Check your framing before a call. Start the preview, switch cameras or put the camera back in standby.",
    features: ["Mirror toggle", "Camera selection"],
    paths: {
      png: '/desktop-screens/mask-glance.png',
      webp: '/desktop-screens/mask-glance.webp'
    }
  },
  {
    id: 'daily-bugle',
    title: 'Daily Bugle',
    subtitle: "Local forecast",
    source: '12-daily-bugle.png',
    filename: 'daily-bugle',
    accentColor: '#FF6B6B', // Scarlet Horizon
    category: 'Sensory Desk',
    badge: "Local forecast",
    description: "See current conditions and upcoming hourly temperatures, switch units or refresh the Open-Meteo forecast.",
    features: ["Hourly temperatures", "Celsius and Fahrenheit"],
    paths: {
      png: '/desktop-screens/daily-bugle.png',
      webp: '/desktop-screens/daily-bugle.webp'
    }
  }
];
