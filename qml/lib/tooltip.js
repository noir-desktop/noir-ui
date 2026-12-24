.pragma library

// Pure rules for Tooltip: when to show it and where it sits. Tested without
// a window.

// Show only while the host is hovered, the tooltip is active and there is
// something to say.
function canShow(hovered, active, text) {
  return hovered === true && active !== false
    && typeof text === "string" && text.trim() !== "";
}

// Top-left of the label in the host's own coordinates, centered on the side
// named by `placement` (bottom, top, left or right; bottom otherwise) and
// `gap` px away from it.
function position(placement, host, size, gap) {
  var hw = Number(host && host.width) || 0;
  var hh = Number(host && host.height) || 0;
  var w = Number(size && size.width) || 0;
  var h = Number(size && size.height) || 0;
  var g = Number(gap) || 0;
  if (placement === "top") {
    return { x: (hw - w) / 2, y: -h - g };
  }
  if (placement === "right") {
    return { x: hw + g, y: (hh - h) / 2 };
  }
  if (placement === "left") {
    return { x: -w - g, y: (hh - h) / 2 };
  }
  return { x: (hw - w) / 2, y: hh + g };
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
