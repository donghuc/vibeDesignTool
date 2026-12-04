// The only bridge between the window and the main process.
const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('vdt', {
  loadCanvas: () => ipcRenderer.invoke('canvas:load'),
  openProject: slug => ipcRenderer.invoke('project:open', slug),
  createProject: project => ipcRenderer.invoke('project:create', project),
  pullScreen: file => ipcRenderer.invoke('library:pull', file),
  pickReferences: () => ipcRenderer.invoke('reference:pick'),
  pasteReference: picture => ipcRenderer.invoke('reference:paste', picture),
  exportProject: () => ipcRenderer.invoke('export:run'),
  getChat: () => ipcRenderer.invoke('chat:get'),
  appendChat: entry => ipcRenderer.invoke('chat:append', entry),
  getBrief: () => ipcRenderer.invoke('brief:get'),
  setBrief: text => ipcRenderer.invoke('brief:set', text),
  editNode: edit => ipcRenderer.invoke('node:edit', edit),
  keepOption: file => ipcRenderer.invoke('options:keep', file),
  discardOptions: key => ipcRenderer.invoke('options:discard', key),
  setLink: link => ipcRenderer.invoke('flow:link', link),
  setStart: key => ipcRenderer.invoke('flow:start', key),
  undo: () => ipcRenderer.invoke('edit:undo'),
  sendToAgent: message => ipcRenderer.invoke('agent:send', message),
  stopAgent: () => ipcRenderer.invoke('agent:stop'),
  onFrameRendered: handler => ipcRenderer.on('frame:rendered', (_event, payload) => handler(payload)),
  onCanvasChanged: handler => ipcRenderer.on('canvas:changed', () => handler()),
  onLibraryChanged: handler => ipcRenderer.on('library:changed', () => handler()),
  onCanvasZoom: handler => ipcRenderer.on('canvas:zoom', (_event, action) => handler(action)),
  onAgentEvent: handler => ipcRenderer.on('agent:event', (_event, payload) => handler(payload)),
});
