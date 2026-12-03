// The only bridge between the window and the main process.
const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('vdt', {
  loadCanvas: () => ipcRenderer.invoke('canvas:load'),
  editNode: edit => ipcRenderer.invoke('node:edit', edit),
  undo: () => ipcRenderer.invoke('edit:undo'),
  onFrameRendered: handler => ipcRenderer.on('frame:rendered', (_event, payload) => handler(payload)),
  onComponentsChanged: handler => ipcRenderer.on('components:changed', () => handler()),
});
