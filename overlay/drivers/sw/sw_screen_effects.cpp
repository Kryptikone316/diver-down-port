/* SPDX-License-Identifier: GPL-2.0-only
 *
 * This file follows the maths of the game's own screen-reading shader (spherize, from Diver Down by Delta-key and
 * Sklaiser, Escada Games, source code GPL-2.0: https://github.com/Escada-Games/diver_down). It is therefore offered under
 * the GNU General Public License, version 2 (licenses/GPL-2.0.txt in the package), not under the MIT licence of the
 * rest of this repository. The additions by AthruZ (Kryptikone316) in this file are under the same terms.
 */
/* Diver Down's dive ripple on the CPU (replaces the spine's empty sw_screen_effects.cpp through EXTRA_OVERLAY).
 *
 * The game's shader (spherize, a SCREEN_TEXTURE effect on a 100x100 sprite) pulls each pixel from a point nearer to or
 * past the centre of the sprite:
 *   d = distance from the sprite centre in UV units, shelf = clamp(1 - (2d)^2, 0, 1)
 *   offset = direction to the centre * strength / (d^2 + 0.01) * shelf, in screen UV
 * and the game fades "strength" and the sprite's alpha to zero over a second. The direction part only depends on the
 * rectangle size, so it is worked out once; per pixel this is two integer multiplies, a read and a blend. Pixels are
 * taken whole (the GL shader interpolates between them). */
#include "sw_screen_effects.h"

#include "core/math/math_funcs.h"
#include "core/os/memory.h"

#include <stdio.h>
#include <string.h>

#define MARGIN 32 // how far outside the rectangle a pixel may be taken from

void sw_screen_effect(const SWScreenRect &r) {
	if (!r.tex || r.code->find("shelf_curve") < 0) return; // not the spherize shader
	const Map<StringName, Variant>::Element *E = r.params->find("strength");
	float strength = E ? (float)E->get() : 0.0f;
	int alpha = (int)(r.alpha * 255.0f + 0.5f);
	if (!(strength > 0.0f && strength < 0.05f) || alpha <= 0) return; // no distortion: nothing to change
	int w = r.x1 - r.x0, h = r.y1 - r.y0;
	if (w <= 0 || h <= 0 || w > 256 || h > 256 || r.src_w <= 0 || r.src_h <= 0) return;

	// offsets per pixel for strength 1, in target pixels, 8 fraction bits
	static int32_t *ofs = NULL;
	static int tab_w = 0, tab_h = 0, tab_sw = 0, tab_sh = 0;
	if (w != tab_w || h != tab_h || r.width != tab_sw || r.height != tab_sh) {
		tab_w = w;
		tab_h = h;
		tab_sw = r.width;
		tab_sh = r.height;
		if (ofs) memfree(ofs);
		ofs = (int32_t *)memalloc((size_t)w * h * 2 * sizeof(int32_t));
		for (int j = 0; j < h; j++) {
			for (int i = 0; i < w; i++) {
				float dx = 0.5f - (i + 0.5f) / w, dy = 0.5f - (j + 0.5f) / h;
				float d2 = dx * dx + dy * dy;
				float shelf = CLAMP(1.0f - 4.0f * d2, 0.0f, 1.0f);
				float k = d2 > 1e-8f ? shelf / (d2 + 0.01f) / Math::sqrt(d2) : 0.0f;
				ofs[(j * w + i) * 2 + 0] = (int32_t)(dx * k * r.width * 256.0f);
				ofs[(j * w + i) * 2 + 1] = (int32_t)(dy * k * r.height * 256.0f);
			}
		}
		fprintf(stderr, "pt: screen effect: spherize %dx%d\n", w, h);
	}

	// the screen as it is now, around the rectangle (it is read while the rectangle is being rewritten)
	int ax0 = MAX(0, r.x0 - MARGIN), ay0 = MAX(0, r.y0 - MARGIN);
	int ax1 = MIN(r.width, r.x1 + MARGIN), ay1 = MIN(r.height, r.y1 + MARGIN);
	int x0 = MAX(r.x0, r.clip_x0), y0 = MAX(r.y0, r.clip_y0);
	int x1 = MIN(r.x1, r.clip_x1), y1 = MIN(r.y1, r.clip_y1);
	if (x0 >= x1 || y0 >= y1 || ax0 >= ax1 || ay0 >= ay1) return;
	static uint32_t *copy = NULL;
	static size_t copy_size = 0;
	int cw = ax1 - ax0;
	size_t need = (size_t)cw * (ay1 - ay0);
	if (need > copy_size) {
		if (copy) memfree(copy);
		copy = (uint32_t *)memalloc(need * 4);
		copy_size = need;
	}
	for (int y = ay0; y < ay1; y++) memcpy(copy + (size_t)(y - ay0) * cw, r.pix + (size_t)y * r.width + ax0, (size_t)cw * 4);

	int64_t s = (int64_t)(strength * 16777216.0f); // 24 fraction bits
	for (int y = y0; y < y1; y++) {
		int ty = r.src_y + (y - r.y0) * r.src_h / h;
		if (ty < 0 || ty >= r.tex_h) continue;
		const uint32_t *trow = r.tex + (size_t)ty * r.tex_w;
		const int32_t *o = ofs + ((size_t)(y - r.y0) * w + (x0 - r.x0)) * 2;
		uint32_t *row = r.pix + (size_t)y * r.width;
		for (int x = x0; x < x1; x++, o += 2) {
			int tx = r.src_x + (x - r.x0) * r.src_w / w;
			if (tx < 0 || tx >= r.tex_w) continue;
			int a = trow[tx] >> 24; // the sprite's alpha shapes the effect
			if (alpha != 255) a = a * alpha / 255;
			if (!a) continue;
			int sx = x + (int)(((int64_t)o[0] * s + ((int64_t)1 << 31)) >> 32);
			int sy = y + (int)(((int64_t)o[1] * s + ((int64_t)1 << 31)) >> 32);
			sx = CLAMP(sx, ax0, ax1 - 1);
			sy = CLAMP(sy, ay0, ay1 - 1);
			uint32_t src = copy[(size_t)(sy - ay0) * cw + (sx - ax0)];
			uint32_t dst = row[x];
			if (a >= 255) {
				row[x] = (dst & 0xff000000u) | (src & 0x00ffffffu);
				continue;
			}
			int ia = 255 - a;
			int cr = ((src & 255) * a + (dst & 255) * ia + 127) / 255;
			int cg = (((src >> 8) & 255) * a + ((dst >> 8) & 255) * ia + 127) / 255;
			int cb = (((src >> 16) & 255) * a + ((dst >> 16) & 255) * ia + 127) / 255;
			row[x] = (dst & 0xff000000u) | cr | (cg << 8) | (cb << 16);
		}
	}
}
