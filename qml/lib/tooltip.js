.pragma library

// Pure rules for Tooltip: when to show it and where it sits. Tested without
// a window.

// Show only while the host is hovered, the tooltip is active and there is
// something to say.
function canShow(hovered, active, text, rows) {
  var hasText = typeof text === "string" && text.trim() !== "";
  var hasRows = Array.isArray(rows) && rows.length > 0;
  return hovered === true && active !== false && (hasText || hasRows);
}

// Keep only { label, value } pairs of strings (numbers are stringified), so
// a tooltip never renders a malformed row.
function cleanRows(rows) {
  var out = [];
  if (!rows || typeof rows.length !== "number") {
    return out;
  }
  for (var i = 0; i < rows.length; i++) {
    var r = rows[i];
    if (!r || typeof r.label !== "string") {
      continue;
    }
    var v = r.value;
    if (typeof v === "number") {
      v = String(v);
    }
    if (typeof v !== "string") {
      continue;
    }
    out.push({ label: r.label, value: v });
  }
  return out;
}

// Top-left of the label in the host's own coordinates, centered on the side
// named by `placement` (bottom, top, left or right; bottom otherwise) and
// `gap` px away from it.
function position(placement, host, size, gap) {
  var hx = Number(host && host.x) || 0;
  var hy = Number(host && host.y) || 0;
  var hw = Number(host && host.width) || 0;
  var hh = Number(host && host.height) || 0;
  var w = Number(size && size.width) || 0;
  var h = Number(size && size.height) || 0;
  var g = Number(gap) || 0;
  if (placement === "top") {
    return { x: hx + (hw - w) / 2, y: hy - h - g };
  }
  if (placement === "right") {
    return { x: hx + hw + g, y: hy + (hh - h) / 2 };
  }
  if (placement === "left") {
    return { x: hx - w - g, y: hy + (hh - h) / 2 };
  }
  return { x: hx + (hw - w) / 2, y: hy + hh + g };
}

// The side of the label that faces the host: the scale animation grows from
// there, so the label seems to come out of the control.
function origin(placement) {
  if (placement === "top") {
    return "bottom";
  }
  if (placement === "right") {
    return "left";
  }
  if (placement === "left") {
    return "right";
  }
  return "top";
}
