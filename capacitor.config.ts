import type { CapacitorConfig } from '@capacitor/cli';
const config: CapacitorConfig = {
  appId: 'ph.edu.ekii.examination',
  appName: 'EKII / EKIII Examination System',
  webDir: 'www',
  android: { allowMixedContent: false, captureInput: true, webContentsDebuggingEnabled: false },
  server: { androidScheme: 'https' }
};
export default config;
