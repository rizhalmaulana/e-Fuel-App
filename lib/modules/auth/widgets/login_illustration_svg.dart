import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Ilustrasi vektor SVG stasiun bahan bakar PT Teladan Prima Agro:
/// Tangki solar horizontal dengan indikator level & sensor IoT, pipa & katup,
/// serta kanopi & dispenser (pom) solar.
///
/// Disimpan sebagai inline SVG string agar tetap 100% kompatibel dengan
/// Shorebird OTA patch (tanpa perubahan bundel aset).
class TpaFuelStationIllustration extends StatelessWidget {
  final double? height;

  const TpaFuelStationIllustration({super.key, this.height});

  static const String tpaFuelStationSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 420 260">
  <defs>
    <linearGradient id="skyHalo" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#EEF7F3"/>
      <stop offset="100%" stop-color="#FFFFFF" stop-opacity="0"/>
    </linearGradient>
    <linearGradient id="tankBody" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#FFFFFF"/>
      <stop offset="22%" stop-color="#EDF3F6"/>
      <stop offset="72%" stop-color="#D6E2E8"/>
      <stop offset="100%" stop-color="#B8C9D2"/>
    </linearGradient>
    <linearGradient id="tpaStripe" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0%" stop-color="#00553A"/>
      <stop offset="100%" stop-color="#008859"/>
    </linearGradient>
    <linearGradient id="amberGrad" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0%" stop-color="#F27B21"/>
      <stop offset="100%" stop-color="#FBBF0E"/>
    </linearGradient>
    <linearGradient id="dieselFuel" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#FBBF0E"/>
      <stop offset="100%" stop-color="#F27B21"/>
    </linearGradient>
    <linearGradient id="pumpBody" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#0E4A39"/>
      <stop offset="100%" stop-color="#073125"/>
    </linearGradient>
    <linearGradient id="canopyGrad" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0%" stop-color="#00553A"/>
      <stop offset="100%" stop-color="#007A51"/>
    </linearGradient>
    <linearGradient id="groundTurf" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0%" stop-color="#7CB342"/>
      <stop offset="50%" stop-color="#689F38"/>
      <stop offset="100%" stop-color="#7CB342"/>
    </linearGradient>
  </defs>

  <!-- Soft organic background halo -->
  <ellipse cx="210" cy="150" rx="192" ry="102" fill="url(#skyHalo)"/>

  <!-- Subtle clouds -->
  <path d="M56 54 H102 C102 45 95 40 88 41 C85 32 72 31 67 40 C60 40 56 46 56 54 Z" fill="#E9F2EE"/>
  <path d="M188 42 H222 C222 36 217 32 211 33 C208 26 199 26 196 33 C191 33 188 37 188 42 Z" fill="#EEF5F2"/>
  <path d="M352 40 H386 C386 34 381 31 376 31 C373 25 364 25 361 31 C356 31 352 35 352 40 Z" fill="#E9F2EE"/>

  <!-- Distant estate hills -->
  <path d="M24 226 Q95 178 182 214 Q260 184 396 226 Z" fill="#DCEEE4"/>

  <!-- Stylized Oil Palm (Sawit) fronds - Left -->
  <g fill="#5B8F41">
    <path d="M44 224 C32 204 20 186 14 166 C28 175 40 192 50 218 Z"/>
    <path d="M48 224 C42 196 38 170 42 146 C52 166 56 192 56 222 Z" fill="#7AA33B"/>
    <path d="M38 225 C22 214 12 204 6 192 C20 195 34 205 46 222 Z" fill="#4B7C35"/>
  </g>

  <!-- Stylized Oil Palm (Sawit) fronds - Right -->
  <g fill="#5B8F41">
    <path d="M376 224 C388 202 398 184 406 164 C392 174 380 192 370 218 Z"/>
    <path d="M372 224 C378 198 382 174 378 152 C368 172 365 194 365 222 Z" fill="#7AA33B"/>
    <path d="M382 225 C398 214 408 204 414 192 C400 196 386 206 374 222 Z" fill="#4B7C35"/>
  </g>

  <!-- Ground turf ellipse -->
  <ellipse cx="210" cy="234" rx="192" ry="14" fill="url(#groundTurf)"/>
  <ellipse cx="210" cy="231" rx="170" ry="7" fill="#90C256" opacity="0.55"/>

  <!-- Concrete containment pad (bund floor) -->
  <rect x="34" y="218" width="352" height="12" rx="6" fill="#DCE5EA"/>
  <rect x="34" y="225" width="352" height="5" rx="2.5" fill="#B9C8D1"/>

  <!-- ================= FUEL STATION CANOPY (RIGHT) ================= -->
  <rect x="266" y="84" width="9" height="136" fill="#C6D4DC"/>
  <rect x="266" y="84" width="3.5" height="136" fill="#E6EFF3"/>
  <rect x="366" y="84" width="9" height="136" fill="#C6D4DC"/>
  <rect x="366" y="84" width="3.5" height="136" fill="#E6EFF3"/>

  <!-- Pillar base plates -->
  <rect x="261" y="214" width="19" height="6" rx="2" fill="#8EA2AE"/>
  <rect x="361" y="214" width="19" height="6" rx="2" fill="#8EA2AE"/>

  <!-- Canopy Roof Fascia -->
  <rect x="250" y="54" width="142" height="28" rx="9" fill="url(#canopyGrad)"/>
  <rect x="250" y="75" width="142" height="7" rx="3.5" fill="url(#amberGrad)"/>
  <rect x="258" y="57" width="126" height="3" rx="1.5" fill="#FFFFFF" opacity="0.22"/>
  <circle cx="270" cy="66" r="7.5" fill="#073125"/>
  <path d="M270 61 C270 61 274 65.5 274 67.8 C274 70 272.2 71.5 270 71.5 C267.8 71.5 266 70 266 67.8 C266 65.5 270 61 270 61 Z" fill="#FBBF0E"/>
  <rect x="288" y="62.5" width="52" height="3.2" rx="1.6" fill="#FFFFFF" opacity="0.85"/>
  <rect x="288" y="68" width="34" height="2.6" rx="1.3" fill="#A5E3CA" opacity="0.85"/>
  <rect x="296" y="82" width="48" height="3.5" rx="1.5" fill="#FFF4CC"/>

  <!-- ================= CONNECTING PIPELINE & VALVE ================= -->
  <path d="M214 186 V206 H290" fill="none" stroke="#6E8492" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M214 186 V206 H290" fill="none" stroke="#A7BAC5" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/>
  <rect x="208" y="191" width="12" height="4" rx="1.5" fill="#475D6B"/>
  <rect x="242" y="200" width="5" height="12" rx="1.5" fill="#475D6B"/>
  <rect x="249" y="194" width="4" height="12" rx="1" fill="#475D6B"/>
  <rect x="242" y="191" width="18" height="4.5" rx="2.2" fill="#F27B21"/>
  <circle cx="251" cy="206" r="5" fill="#F49D37" stroke="#00553A" stroke-width="1.5"/>

  <!-- ================= HORIZONTAL FUEL STORAGE TANK (LEFT) ================= -->
  <!-- Breather / Vent Pipe -->
  <path d="M84 106 V86 C84 80 94 80 94 85" fill="none" stroke="#6E8492" stroke-width="4" stroke-linecap="round"/>
  <rect x="80" y="102" width="8" height="5" rx="1.5" fill="#475D6B"/>

  <!-- Top Sounding / Inspection Manhole + IoT Antenna -->
  <rect x="131" y="95" width="26" height="13" rx="3" fill="#B8C9D2"/>
  <rect x="127" y="92" width="34" height="5" rx="2.5" fill="#00553A"/>
  <rect x="142.5" y="84" width="3" height="8" rx="1.5" fill="#475D6B"/>
  <circle cx="144" cy="83" r="2.8" fill="#F27B21"/>
  <path d="M137 78 Q144 72 151 78" fill="none" stroke="#008859" stroke-width="2" stroke-linecap="round"/>
  <path d="M133 73 Q144 65 155 73" fill="none" stroke="#008859" stroke-width="1.8" stroke-linecap="round" opacity="0.55"/>

  <!-- Tank Saddle Supports (Dudukan Tangki) -->
  <path d="M74 182 L80 218 H104 L108 184 Z" fill="#5D7382"/>
  <path d="M78 184 L83 218 H90 L88 184 Z" fill="#7D94A3"/>
  <rect x="74" y="214" width="36" height="6" rx="2" fill="#3F5563"/>

  <path d="M180 184 L184 218 H208 L214 182 Z" fill="#5D7382"/>
  <path d="M184 184 L187 218 H194 L192 184 Z" fill="#7D94A3"/>
  <rect x="178" y="214" width="36" height="6" rx="2" fill="#3F5563"/>

  <!-- Horizontal Cylindrical Tank Body -->
  <rect x="44" y="106" width="200" height="82" rx="40" fill="url(#tankBody)" stroke="#9AB0BD" stroke-width="1.6"/>
  <rect x="72" y="112" width="144" height="8" rx="4" fill="#FFFFFF" opacity="0.72"/>

  <!-- Curved End-Cap Seam Lines -->
  <path d="M76 107 C66 132 66 162 76 187" fill="none" stroke="#A5B8C4" stroke-width="1.5"/>
  <path d="M212 107 C222 132 222 162 212 187" fill="none" stroke="#A5B8C4" stroke-width="1.5"/>

  <!-- TPA Corporate Horizontal Branding Stripes on Tank -->
  <rect x="76" y="139" width="136" height="12" fill="url(#tpaStripe)"/>
  <rect x="76" y="151" width="136" height="4.5" fill="url(#amberGrad)"/>

  <!-- Structural Steel Support Straps -->
  <rect x="88" y="105" width="7" height="84" rx="2.5" fill="#7C92A0"/>
  <rect x="90" y="105" width="2" height="84" fill="#B5C6D0"/>
  <rect x="193" y="105" width="7" height="84" rx="2.5" fill="#7C92A0"/>
  <rect x="195" y="105" width="2" height="84" fill="#B5C6D0"/>

  <!-- Fuel Level Gauge Card on Tank Center -->
  <rect x="122" y="121" width="44" height="52" rx="9" fill="#FFFFFF" stroke="#00553A" stroke-width="2"/>
  <rect x="131" y="129" width="14" height="36" rx="5" fill="#EBF2F5"/>
  <rect x="131" y="141" width="14" height="24" rx="5" fill="url(#dieselFuel)"/>
  <line x1="149" y1="133" x2="157" y2="133" stroke="#8FA3B0" stroke-width="2" stroke-linecap="round"/>
  <line x1="149" y1="141" x2="159" y2="141" stroke="#008859" stroke-width="2.2" stroke-linecap="round"/>
  <line x1="149" y1="149" x2="157" y2="149" stroke="#8FA3B0" stroke-width="2" stroke-linecap="round"/>
  <line x1="149" y1="157" x2="159" y2="157" stroke="#F27B21" stroke-width="2.2" stroke-linecap="round"/>

  <!-- Steel Access Ladder on Left of Tank -->
  <g stroke="#475D6B" stroke-width="2.5" stroke-linecap="round">
    <line x1="57" y1="127" x2="57" y2="218"/>
    <line x1="69" y1="124" x2="69" y2="218"/>
    <line x1="57" y1="136" x2="69" y2="136"/>
    <line x1="57" y1="149" x2="69" y2="149"/>
    <line x1="57" y1="162" x2="69" y2="162"/>
    <line x1="57" y1="175" x2="69" y2="175"/>
    <line x1="57" y1="188" x2="69" y2="188"/>
    <line x1="57" y1="201" x2="69" y2="201"/>
  </g>

  <!-- ================= FUEL DISPENSER / POM SOLAR (RIGHT) ================= -->
  <rect x="282" y="211" width="76" height="9" rx="3" fill="#475D6B"/>
  <rect x="288" y="114" width="60" height="99" rx="9" fill="url(#pumpBody)"/>
  <rect x="288" y="114" width="60" height="12" rx="6" fill="#008859"/>
  <rect x="288" y="122" width="60" height="3.5" fill="url(#amberGrad)"/>

  <!-- Digital Meter Screen -->
  <rect x="296" y="133" width="44" height="24" rx="5" fill="#F27B21"/>
  <rect x="299" y="136" width="38" height="18" rx="3" fill="#FFF7E2"/>
  <rect x="303" y="140" width="16" height="4" rx="1.5" fill="#00553A"/>
  <rect x="322" y="140" width="11" height="4" rx="1.5" fill="#F27B21"/>
  <rect x="303" y="147" width="24" height="3" rx="1.5" fill="#8FA3B0"/>

  <!-- Control Buttons & Status LED -->
  <circle cx="301" cy="166" r="2.8" fill="#4CAF50"/>
  <rect x="308" y="163.5" width="12" height="5" rx="2" fill="#2A6B56"/>
  <rect x="324" y="163.5" width="12" height="5" rx="2" fill="#2A6B56"/>

  <!-- Lower Service Panel with Louvers -->
  <rect x="297" y="176" width="42" height="28" rx="4" fill="#0A3D2E" stroke="#1E664F" stroke-width="1.2"/>
  <line x1="305" y1="183" x2="331" y2="183" stroke="#53A086" stroke-width="2" stroke-linecap="round"/>
  <line x1="305" y1="189" x2="331" y2="189" stroke="#53A086" stroke-width="2" stroke-linecap="round"/>
  <line x1="305" y1="195" x2="331" y2="195" stroke="#53A086" stroke-width="2" stroke-linecap="round"/>

  <!-- Side Hose Mount & Flexible Fuel Hose -->
  <circle cx="348" cy="166" r="4.5" fill="#475D6B"/>
  <path d="M348 166 C362 166 364 196 376 194 C387 192 382 158 369 144" fill="none" stroke="#334E68" stroke-width="4.5" stroke-linecap="round"/>

  <!-- Fuel Nozzle (Amber/Gold) -->
  <g transform="translate(362, 128) rotate(-26)">
    <rect x="0" y="10" width="22" height="10" rx="3.5" fill="#F27B21"/>
    <path d="M5 20 L8 26 H17 L19 20" fill="none" stroke="#FBBF0E" stroke-width="2.5" stroke-linejoin="round"/>
    <line x1="11" y1="20" x2="12" y2="24" stroke="#00553A" stroke-width="2" stroke-linecap="round"/>
    <path d="M21 13 L35 9 L36 13 L21 17 Z" fill="#1E3549"/>
  </g>

  <!-- Crisp Diesel Droplet -->
  <path d="M401 136 C401 136 406 142.5 406 145.5 C406 148.3 403.8 150.5 401 150.5 C398.2 150.5 396 148.3 396 145.5 C396 142.5 401 136 401 136 Z" fill="#F49D37"/>
  <circle cx="399.5" cy="145" r="1.4" fill="#FFF4CC"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      tpaFuelStationSvg,
      height: height,
      fit: BoxFit.contain,
    );
  }
}
