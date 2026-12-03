// Matching a point on the canvas to the component under it.
// Frames come from the Player: { "<id path>": { x, y, width, height } } in screen points.

/**
 * The innermost frame that contains the point: the smallest by area, and among equals the
 * deepest id path. Frames of zero size are ignored. Returns the id path or null.
 */
function hitTest(frames, x, y) {
  let best = null;
  for (const [id, f] of Object.entries(frames)) {
    if (!(f.width > 0 && f.height > 0)) continue;
    if (x < f.x || y < f.y || x > f.x + f.width || y > f.y + f.height) continue;
    const area = f.width * f.height;
    const depth = id.split('/').length;
    if (!best || area < best.area - 0.01 || (Math.abs(area - best.area) <= 0.01 && depth > best.depth)) {
      best = { id, area, depth };
    }
  }
  return best ? best.id : null;
}

/** The id paths from the outermost frame down to `id`, for a breadcrumb. */
function ancestors(frames, id) {
  const parts = id.split('/');
  const out = [];
  for (let i = 1; i <= parts.length; i++) {
    const candidate = parts.slice(0, i).join('/');
    if (frames[candidate]) out.push(candidate);
  }
  return out;
}

module.exports = { hitTest, ancestors };
