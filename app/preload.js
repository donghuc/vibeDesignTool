// The only bridge between the window and the main process.
const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('vdt', {
  listScreens: () => ipcRenderer.invoke('screens:list'),
  openScreen: file => ipcRenderer.invoke('screen:open', file),
  onRendered: handler => ipcRenderer.on('screen:rendered', (_event, payload) => handler(payload)),
});
