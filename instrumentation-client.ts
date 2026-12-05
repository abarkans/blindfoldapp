import * as Sentry from "@sentry/nextjs";

Sentry.init({
  dsn: process.env.NEXT_PUBLIC_SENTRY_DSN,
  environment: process.env.NODE_ENV,
  tracesSampleRate: 0.1,
  // No session replay — avoids capturing DOM/input data (GDPR)
  replaysSessionSampleRate: 0,
  replaysOnErrorSampleRate: 0,
  debug: false,
  // Vercel Speed Insights/Analytics serve from /<16-hex>/script.js and use
  // ES2023 APIs (Array#findLast) that throw on Safari < 15.4 / Chrome < 97.
  // Third-party noise, not app errors.
  // app:///executors/*.js is injected by a host environment (bot/in-app
  // browser), wraps fetch and throws on every RSC prefetch. Not our code.
  denyUrls: [/\/[0-9a-f]{16}\/script\.js/, /^app:\/\/\/executors\//],
});

// Lets Sentry trace App Router client-side navigations.
export const onRouterTransitionStart = Sentry.captureRouterTransitionStart;
