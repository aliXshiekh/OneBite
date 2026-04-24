importScripts("https://www.gstatic.com/firebasejs/8.10.0/firebase-app.js");
importScripts("https://www.gstatic.com/firebasejs/8.10.0/firebase-messaging.js");

firebase.initializeApp({
  apiKey: 'AIzaSyCjz2tHCl4uHFFtH3V3WdesMF7fyutnMqo',
  appId: '1:909131590851:web:fe004c381189a19f7c4676',
  messagingSenderId: '909131590851',
  projectId: 'returant-app-008',
  authDomain: 'returant-app-008.firebaseapp.com',
  storageBucket: 'returant-app-008.firebasestorage.app',
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log('[firebase-messaging-sw.js] Received background message ', payload);
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: '/firebase-logo.png'
  };

  self.registration.showNotification(notificationTitle,
    notificationOptions);
});
