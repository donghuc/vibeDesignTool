// The only bridge between the window and the main process.
const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('vdt', {
  loadCanvas: () => ipcRenderer.invoke('canvas:load'),
  editNode: edit => ipcRenderer.invoke('node:edit', edit),
  undo: () => ipcRenderer.invoke('edit:undo'),
  onFrameRendered: handler => ipcRenderer.on('frame:rendered', (_event, payload) => handler(payload)),
  onCanvasChanged: handler => ipcRenderer.on('canvas:changed', () => handler()),
  sendToAgent: message => ipcRenderer.invoke('agent:send', message),
  stopAgent: () => ipcRenderer.invoke('agent:stop'),
  onAgentEvent: handler => ipcRenderer.on('agent:event', (_event, payload) => handler(payload)),
});
