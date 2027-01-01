#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float uTime;
    float uWidth;
    float uHeight;
    float uSafeScale;
    float uIsLight;
    vec4 uBgColor;
    vec4 uGreen;
    vec4 uCyan;
    vec4 uBlue;
    vec4 uViolet;
};

float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

vec3 auroraPalette(float t) {
    float c = clamp(t, 0.0, 1.0);
    if (c < 0.34) {
        return mix(uGreen.rgb, uCyan.rgb, c / 0.34);
    }
    if (c < 0.68) {
        return mix(uCyan.rgb, uBlue.rgb, (c - 0.34) / 0.34);
    }
    return mix(uBlue.rgb, uViolet.rgb, (c - 0.68) / 0.32);
}

float dipoleLineY(float x, float idx, float side, float t) {
    // x in [-1, 1], returns normalized y in [0, 1]
    float spread = 0.105 + idx * 0.072;
    float sPinch = x / sqrt(x * x + 0.16);
    float bend = side * spread * sPinch;
    float arch = side * (0.045 + idx * 0.018) * sin(x * 3.14159265) * (1.0 - x * x * 0.35);

    float phase = idx * 0.62 + side * 0.95;
    float wave1 = sin(x * 3.2 + t * 0.52 + phase) * (0.022 + idx * 0.005);
    float wave2 = cos(x * 5.6 - t * 0.36 + phase * 1.3) * 0.009;
    float centerDrift = sin(t * 0.30 + idx * 0.45) * 0.012;

    return 0.50 + bend + arch * 0.25 + wave1 + wave2 + centerDrift;
}

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 res = max(vec2(uWidth, uHeight), vec2(1.0));
    float t = uTime;
    float xN = uv.x * 2.0 - 1.0;

    // ==========================================
    // 1. Bruma polar superior (sin Canvas FBO)
    // ==========================================
    vec2 mistD = (uv - vec2(0.50, -0.10)) / vec2(0.76, 0.46);
    float mist = exp(-dot(mistD, mistD) * 2.1);
    vec3 mistCol = uGreen.rgb;
    float mistAmt = mist * (uIsLight > 0.5 ? 0.065 : 0.085);

    // ==========================================
    // 2. Cortinas fluidas de aurora boreal
    // ==========================================
    float ray1 = 0.72 + 0.28 * sin(uv.x * 26.0 + t * 0.28 + sin(uv.x * 7.0 - t * 0.19) * 2.2);
    float ray2 = 0.76 + 0.24 * sin(uv.x * 19.0 - t * 0.22 + cos(uv.x * 5.5 + t * 0.15) * 1.9);

    float c1Center = 0.27
        + sin(xN * 2.4 + t * 0.26) * 0.055
        + cos(xN * 4.3 - t * 0.18) * 0.022;
    float d1 = uv.y - c1Center;
    float w1 = d1 < 0.0 ? 0.14 : 0.085;
    float c1 = exp(-(d1 * d1) / (2.0 * w1 * w1)) * ray1;
    vec3 c1Col = auroraPalette(clamp(uv.x * 0.85 + sin(t * 0.16) * 0.08, 0.0, 1.0));

    float c2Center = 0.73
        + cos(xN * 2.1 - t * 0.21 + 1.4) * 0.055
        + sin(xN * 3.9 + t * 0.14) * 0.024;
    float d2 = uv.y - c2Center;
    float w2 = d2 > 0.0 ? 0.15 : 0.090;
    float c2 = exp(-(d2 * d2) / (2.0 * w2 * w2)) * ray2;
    vec3 c2Col = auroraPalette(clamp(0.35 + uv.x * 0.65 - cos(t * 0.14) * 0.07, 0.0, 1.0));

    float curtainAlphaScale = uIsLight > 0.5 ? 0.075 : 0.125;
    float curtainHaze = c1 * curtainAlphaScale + c2 * (curtainAlphaScale * 0.82);
    vec3 curtainSum = c1Col * (c1 * curtainAlphaScale) + c2Col * (c2 * curtainAlphaScale * 0.82);

    // ==========================================
    // 3. 10 líneas dipolares de campo magnético
    //    con anti-aliasing analítico y pulsos
    // ==========================================
    float eps = 0.004;
    float pxToY = 1.0 / res.y;
    float halfWidthPx = 1.15;
    float coreEnergy = 0.0;
    float haloEnergy = 0.0;
    float pulseEnergy = 0.0;
    vec3 lineAccum = vec3(0.0);
    vec3 pulseAccum = vec3(0.0);

    float specShift = sin(t * 0.22) * 0.08;
    vec3 baseGradCol = auroraPalette(uv.x * 0.82 + uv.y * 0.18 + specShift);

    for (int s = 0; s < 2; s++) {
        float side = (s == 0) ? -1.0 : 1.0;
        for (int i = 0; i < 5; i++) {
            float fi = float(i);
            float yC = dipoleLineY(xN, fi, side, t);
            float yL = dipoleLineY(xN - eps, fi, side, t);
            float yR = dipoleLineY(xN + eps, fi, side, t);

            // Pendiente real en espacio de píxeles para grosor uniforme
            float dyDx = ((yR - yL) * res.y) / (2.0 * eps * res.x);
            float invNorm = inversesqrt(1.0 + dyDx * dyDx);
            float distPx = abs(uv.y - yC) * res.y * invNorm;

            // Línea nítida anti-aliased y halo magnético suave
            float isKey = (i == 0 || i == 2 || i == 4) ? 1.0 : 0.72;
            float line = (1.0 - smoothstep(halfWidthPx * 0.45, halfWidthPx * 1.45, distPx)) * isKey;
            float halo = exp(-distPx * distPx * 0.045) * 0.16 * isKey;

            // Fade suave en los extremos laterales
            float edgeX = smoothstep(0.0, 0.08, uv.x) * (1.0 - smoothstep(0.92, 1.0, uv.x));
            float lineWeight = (line * (uIsLight > 0.5 ? 0.34 : 0.48) + halo * (uIsLight > 0.5 ? 0.14 : 0.26)) * (0.65 + 0.35 * edgeX);

            coreEnergy += line * (0.65 + 0.35 * edgeX);
            haloEnergy += halo * (0.65 + 0.35 * edgeX);

            float lineToneT = clamp(uv.x * 0.78 + fi * 0.06 + (s == 1 ? 0.14 : 0.0) + specShift, 0.0, 1.0);
            vec3 lCol = auroraPalette(lineToneT);
            lineAccum += lCol * lineWeight;

            // Pulso de flujo luminoso en líneas alternas
            float pIdx = fi + float(s) * 5.0;
            float hasPulse = (i == 0 || i == 2 || (i == 4 && s == 0)) ? 1.0 : 0.0;
            if (hasPulse > 0.5) {
                float speed = 0.085 + 0.018 * mod(pIdx, 3.0);
                float head = fract(t * speed + pIdx * 0.317) * 1.30 - 0.15;
                float dPulse = uv.x - head;
                float tail = exp(-max(0.0, -dPulse) * 18.0) * smoothstep(0.03, -0.005, dPulse);
                float headFade = smoothstep(-0.12, 0.05, head) * (1.0 - smoothstep(0.95, 1.12, head));
                float pulseShape = tail * headFade;
                float pCore = (1.0 - smoothstep(0.0, 2.2, distPx)) * pulseShape;
                float pGlow = exp(-distPx * distPx * 0.025) * pulseShape * 0.42;
                float pAmt = (pCore * (uIsLight > 0.5 ? 0.55 : 0.85) + pGlow * (uIsLight > 0.5 ? 0.20 : 0.45));
                vec3 pCol = mix(auroraPalette(clamp(head, 0.0, 1.0)), vec3(1.0), uIsLight > 0.5 ? 0.0 : 0.25);
                pulseAccum += pCol * pAmt;
                pulseEnergy += pAmt;
            }
        }
    }

    // ==========================================
    // 4. Máscara radial adaptativa de zona segura
    //    (analítica y 100% libre de rectángulos)
    // ==========================================
    vec2 safeCenter = vec2(0.50, 0.495);
    vec2 safeRadii = vec2(0.37, 0.36) * max(uSafeScale, 0.5);
    float safeDist = length((uv - safeCenter) / safeRadii);
    float safeMask = mix(0.10, 1.0, smoothstep(0.32, 1.18, safeDist));

    // Mantener un toque sutil de bruma polar superior incluso sobre la máscara
    float finalMistAmt = mistAmt * mix(0.55, 1.0, smoothstep(0.15, 1.0, safeDist));
    vec3 effectRgb = mistCol * finalMistAmt + (curtainSum + lineAccum + pulseAccum) * safeMask;
    float effectStrength = clamp(
        finalMistAmt + (curtainHaze + (coreEnergy * 0.32 + haloEnergy * 0.14) + pulseEnergy * 0.55) * safeMask,
        0.0,
        1.0
    );

    // ==========================================
    // 5. Composición final + Dithering anti-banding
    // ==========================================
    vec3 finalRgb;
    if (uIsLight > 0.5) {
        vec3 pigment = effectRgb / max(effectStrength, 0.001);
        float blendAmt = clamp(effectStrength * 0.85, 0.0, 0.88);
        finalRgb = mix(uBgColor.rgb, pigment, blendAmt);
    } else {
        finalRgb = uBgColor.rgb + effectRgb;
    }

    // Dithering sub-LSB para gradientes sedosos en OLED puro (#000000)
    float dither = (hash12(uv * res + fract(t * 0.13) * 100.0) - 0.5) / 255.0;
    finalRgb = clamp(finalRgb + dither, 0.0, 1.0);

    // Salida premultiplicada opaca: sin halos ni artefactos al animar qt_Opacity
    fragColor = vec4(finalRgb, 1.0) * qt_Opacity;
}
