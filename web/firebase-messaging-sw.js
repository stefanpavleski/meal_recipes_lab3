// Service worker за Firebase Cloud Messaging: ги прима push пораките
// кога апликацијата не е отворена во browser-от.
importScripts("https://www.gstatic.com/firebasejs/13.4.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/13.4.0/firebase-messaging-compat.js");

firebase.initializeApp({
  apiKey: "AIzaSyDCtUyleJs8_GpS1FGl8sVF7ZuQCoX2D3o",
  appId: "1:130622193639:web:57f0e65b8e89a1a6348742",
  messagingSenderId: "130622193639",
  projectId: "meal-recipes-lab3-sp",
  authDomain: "meal-recipes-lab3-sp.firebaseapp.com",
  storageBucket: "meal-recipes-lab3-sp.firebasestorage.app",
});

firebase.messaging();
