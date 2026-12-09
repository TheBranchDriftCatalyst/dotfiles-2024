// CRT pass for Ghostty (custom-shader, Shadertoy-style API).
// Turned up from the original "restrained" pass: hotter bloom, deeper
// vignette, heavier scanlines, plus a focus-reactive neon edge-glow
// border that lives in the window-padding band and tracks the live
// palette glow color (iCursorColor == p.glow from ghostty.nix) — this
// re-themes itself automatically if hosts/<host>/palette.nix changes.
// Delete the custom-shader line in ghostty.nix to turn all of this off.

float scanline(vec2 uv, float res) {
  // 4.5% dip on alternating lines (was 2.5%) — still soft enough that
  // retina displays don't moiré.
  return 1.0 - 0.045 * (0.5 + 0.5 * sin(uv.y * res * 3.14159));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec2 uv = fragCoord / iResolution.xy;
  vec3 col = texture(iChannel0, uv).rgb;

  // bloom: four-tap cross, additive (was a 2-tap horizontal whisper)
  vec2 px = 1.0 / iResolution.xy;
  vec3 glow = texture(iChannel0, uv + vec2(px.x, 0.0)).rgb
            + texture(iChannel0, uv - vec2(px.x, 0.0)).rgb
            + texture(iChannel0, uv + vec2(0.0, px.y)).rgb
            + texture(iChannel0, uv - vec2(0.0, px.y)).rgb;
  col += glow * 0.08;

  // scanlines
  col *= scanline(uv, iResolution.y * 0.5);

  // vignette — corners fall off ~10% (was 6%)
  vec2 v = uv * (1.0 - uv);
  col *= 0.90 + 0.10 * pow(v.x * v.y * 15.0, 0.25);

  // neon edge-glow border — lives in the window-padding band, colored
  // from the live palette glow (iCursorColor), bright when focused,
  // dim when not, with a quick decaying flash on any focus change.
  float edgeDist = min(min(fragCoord.x, iResolution.x - fragCoord.x),
                        min(fragCoord.y, iResolution.y - fragCoord.y));
  float borderBand = 1.0 - smoothstep(0.0, 10.0, edgeDist);
  float focusLevel = mix(0.3, 1.0, float(iFocus));
  float pulse = exp(-iTimeFocus * 5.0);
  float glowStrength = clamp(focusLevel + pulse * 0.4, 0.0, 1.0);
  col = mix(col, iCursorColor, borderBand * glowStrength * 0.85);

  fragColor = vec4(col, 1.0);
}
