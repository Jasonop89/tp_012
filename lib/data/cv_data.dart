import 'package:flutter/material.dart';

/// Central data model for the portfolio.
/// Update the placeholder values in [ProfileData] with your personal details
/// before publishing your final CV.
enum ProjectVisualType {
  espHomeIr,
  fastApiLinux,
  systemsC,
  neuroDaqBci,
  matlabAdc,
  flutterGameCv,
}

enum LabVisualType { rateCalculator, securityLabs, automationTooling }

class ContactLink {
  const ContactLink({
    required this.label,
    required this.value,
    required this.icon,
    this.isPlaceholder = false,
    this.copyable = true,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool isPlaceholder;
  final bool copyable;
}

class EngineeringProject {
  const EngineeringProject({
    required this.id,
    required this.indexLabel,
    required this.title,
    required this.period,
    required this.category,
    required this.shortSummary,
    required this.architectureNotes,
    required this.highlights,
    required this.tags,
    required this.visualType,
    required this.accentHex,
    required this.status,
  });

  final String id;
  final String indexLabel;
  final String title;
  final String period;
  final String category;
  final String shortSummary;
  final String architectureNotes;
  final List<String> highlights;
  final List<String> tags;
  final ProjectVisualType visualType;
  final int accentHex;
  final String status;
}

class LabItem {
  const LabItem({
    required this.title,
    required this.period,
    required this.category,
    required this.summary,
    required this.tags,
    required this.visualType,
    required this.accentHex,
  });

  final String title;
  final String period;
  final String category;
  final String summary;
  final List<String> tags;
  final LabVisualType visualType;
  final int accentHex;
}

class SkillCategory {
  const SkillCategory({
    required this.id,
    required this.label,
    required this.icon,
    required this.items,
  });

  final String id;
  final String label;
  final IconData icon;
  final List<String> items;
}

class RadarMetric {
  const RadarMetric({
    required this.label,
    required this.shortLabel,
    required this.value,
  });

  final String label;
  final String shortLabel;
  final double value;
}

class LanguageItem {
  const LanguageItem({
    required this.name,
    required this.level,
    required this.detail,
    required this.progress,
    required this.accentHex,
  });

  final String name;
  final String level;
  final String detail;
  final double progress;
  final int accentHex;
}

class ProfileData {
  const ProfileData._();

  // TODO: Replace placeholder values with your real name and contact details.
  static const String name = 'Your Name (Placeholder)';
  static const String initials = 'YN';
  static const String handle = 'engineer@itc-portfolio';
  static const String targetTitle =
      'Telecommunication & Network Engineering Undergraduate | '
      'Embedded, Systems & Software Engineer';
  static const String location =
      'Phnom Penh, Cambodia (UTC+7 — open to local internships & remote roles)';
  static const String shortLocation = 'Phnom Penh, Cambodia';
  static const String timezone = 'UTC+7';
  static const String availability = 'OPEN TO INTERNSHIPS & REMOTE ROLES';

  static const String summary =
      'Year 4, Semester 1 undergraduate in Telecommunication and Network '
      'Engineering at the Institute of Technology of Cambodia (ITC) '
      '(targeting GPA > 3.5). Bridges RF, signal processing, and networking '
      'fundamentals with hands-on systems programming (C), embedded/IoT '
      'engineering (ESP32, ESPHome, MQTT), Linux infrastructure, and '
      'cross-platform development (Flutter, FastAPI). Seeking local '
      'telecom/network engineering internships or remote junior engineering '
      'roles.';

  static const List<ContactLink> links = [
    ContactLink(
      label: 'Email',
      value: 'your.email@example.com',
      icon: Icons.mail_outline_rounded,
      isPlaceholder: true,
    ),
    ContactLink(
      label: 'Phone',
      value: '+855 XX XXX XXX',
      icon: Icons.phone_outlined,
      isPlaceholder: true,
    ),
    ContactLink(
      label: 'GitHub (CV Site)',
      value: 'https://jasonop89.github.io/tp_012/',
      icon: Icons.code_rounded,
    ),
    ContactLink(
      label: 'LinkedIn',
      value: 'https://linkedin.com/in/your-profile',
      icon: Icons.badge_outlined,
      isPlaceholder: true,
    ),
  ];

  // Education
  static const String university = 'Institute of Technology of Cambodia (ITC)';
  static const String universityLocation = 'Phnom Penh, Cambodia';
  static const String degree =
      'B.Eng. in Telecommunication and Network Engineering (formerly GTR)';
  static const String currentYear = 'Year 4, Semester 1';
  static const String gpaGoal =
      "Cumulative GPA > 3.5 / 4.0 (preparing for international Master's applications)";
  static const double gpaTargetRatio = 3.55 / 4.0;
  static const String languageProgram =
      'DELF A2 French (ITC courses in coordination with Institut français du Cambodge / IFC)';

  static const List<String> currentCoursework = [
    'Analog & Digital Communication Systems',
    'Digital Signal Processing (DSP)',
    'Microwave Circuit & Antenna',
    'Mobile Application Development (Flutter)',
    'VHDL Digital Logic Design',
  ];

  static const List<String> completedCoursework = [
    'Computer Networks',
    'Random Processes',
    'Electromagnetic Fields & Waves',
    'Filter Design',
    'Microcontrollers & Sensors',
    'Object-Oriented Programming (Java)',
    'Discrete Mathematics',
  ];

  static const List<SkillCategory> skillCategories = [
    SkillCategory(
      id: 'languages',
      label: 'Languages',
      icon: Icons.terminal_rounded,
      items: [
        'C (GCC, ASan, UBSan)',
        'Python',
        'Dart',
        'Java',
        'VHDL',
        'MATLAB',
        'Bash',
        'Node.js',
        'AutoHotkey',
      ],
    ),
    SkillCategory(
      id: 'frameworks',
      label: 'Frameworks & EDA',
      icon: Icons.layers_outlined,
      items: [
        'Flutter',
        'FastAPI',
        'JavaFX',
        'Intel Quartus',
        'Questa/ModelSim',
        'Git/GitHub Codespaces',
        'Tampermonkey',
      ],
    ),
    SkillCategory(
      id: 'embedded',
      label: 'Embedded & Hardware',
      icon: Icons.memory_rounded,
      items: [
        'ESP32-C6 DevKitC-1',
        'ESP32-S3',
        'ESP32 DEVKIT V1',
        'Arduino',
        'DS18B20',
        'TSAL6100 IR LED',
        'L298N',
        'SMD soldering',
        'Wokwi',
        'Fritzing',
      ],
    ),
    SkillCategory(
      id: 'infra',
      label: 'Infrastructure & Security',
      icon: Icons.router_outlined,
      items: [
        'Linux (Ubuntu, WSL Ubuntu, Parrot OS)',
        'VirtualBox',
        'systemd',
        'Home Assistant',
        'ESPHome',
        'Mosquitto MQTT',
        'Nmap',
        'HackTheBox Academy',
      ],
    ),
    SkillCategory(
      id: 'design',
      label: 'Design & Productivity',
      icon: Icons.palette_outlined,
      items: ['Adobe Illustrator (vector emblems/UI assets)', 'Google Sheets'],
    ),
  ];

  static const List<RadarMetric> radarMetrics = [
    RadarMetric(
      label: 'RF, DSP & Telecom',
      shortLabel: 'RF / DSP',
      value: 0.86,
    ),
    RadarMetric(label: 'Embedded & IoT', shortLabel: 'EMBEDDED', value: 0.88),
    RadarMetric(label: 'Systems & C', shortLabel: 'SYS / C', value: 0.78),
    RadarMetric(
      label: 'Linux & Networks',
      shortLabel: 'NET / OPS',
      value: 0.82,
    ),
    RadarMetric(
      label: 'Software & Flutter',
      shortLabel: 'SOFTWARE',
      value: 0.84,
    ),
  ];

  static const List<EngineeringProject> projects = [
    EngineeringProject(
      id: 'esphome-ir',
      indexLabel: 'PRJ-01',
      title: 'ESPHome IR Climate Controller',
      period: 'Sep – Oct 2026',
      category: 'EMBEDDED / IOT',
      status: 'LOCAL-FIRST',
      shortSummary:
          'Self-hosted IoT device on ESP32-C6 DevKitC-1 + TSAL6100 IR LED '
          'integrated with Home Assistant OS and Mosquitto MQTT for zero-cloud '
          'local appliance control.',
      architectureNotes:
          'Eliminates vendor cloud dependencies by routing climate control '
          'commands over a local LAN broker (Mosquitto MQTT) between Home '
          'Assistant OS and an ESPHome node running on the ESP32-C6 DevKitC-1. '
          'Commands modulate a 38 kHz carrier through a TSAL6100 high-output IR '
          'emitter for deterministic, low-latency appliance actuation.',
      highlights: [
        'Zero-cloud architecture using Home Assistant OS & Mosquitto MQTT',
        'ESP32-C6 DevKitC-1 driving TSAL6100 IR LED carrier modulation',
        'Self-hosted declarative firmware managed via ESPHome',
      ],
      tags: [
        'ESP32-C6 DevKitC-1',
        'ESPHome',
        'TSAL6100 IR LED',
        'Home Assistant OS',
        'Mosquitto MQTT',
      ],
      visualType: ProjectVisualType.espHomeIr,
      accentHex: 0xFF22D3EE,
    ),
    EngineeringProject(
      id: 'fastapi-vm',
      indexLabel: 'PRJ-02',
      title: 'FastAPI Persistent Service on Linux VM',
      period: 'Jan 2026',
      category: 'LINUX / BACKEND',
      status: 'SYSTEMD ACTIVE',
      shortSummary:
          'Deployed a Python FastAPI web application as a persistent systemd '
          'service inside a Linux VirtualBox VM accessible from Windows.',
      architectureNotes:
          'Configured a Linux guest inside VirtualBox with host-to-guest '
          'network bridging/forwarding so the Windows host accesses live HTTP '
          'endpoints seamlessly. Wrapped the ASGI server in a managed systemd '
          'unit for automatic startup, restart policies, and journald logging.',
      highlights: [
        'Persistent background lifecycle managed via systemd service unit',
        'Cross-OS networking configured between Windows host and VirtualBox VM',
        'Structured Python FastAPI backend ready for local service testing',
      ],
      tags: ['Python', 'FastAPI', 'Linux', 'systemd', 'VirtualBox'],
      visualType: ProjectVisualType.fastApiLinux,
      accentHex: 0xFF34D399,
    ),
    EngineeringProject(
      id: 'systems-c',
      indexLabel: 'PRJ-03',
      title: 'Systems Programming in C (6-Month Roadmap)',
      period: 'Dec 2026 – Present',
      category: 'LOW-LEVEL SYSTEMS',
      status: 'IN PROGRESS',
      shortSummary:
          'Building low-level C fundamentals inside WSL Ubuntu using GCC with '
          'AddressSanitizer and UndefinedBehaviorSanitizer (e.g., my_strlen '
          'and memory layout labs).',
      architectureNotes:
          'Structured 6-month deliberate practice focused on pointers, memory '
          'segments (text/data/bss/heap/stack), manual string routines such as '
          'my_strlen, and strict compile-time/runtime verification using GCC '
          'flags combined with ASan and UBSan inside WSL Ubuntu.',
      highlights: [
        'WSL Ubuntu + GCC workflow with ASan & UBSan enabled by default',
        'Memory layout exploration across stack, heap, BSS, data, and text',
        'Ground-up standard library exercises including pointer-based my_strlen',
      ],
      tags: ['C', 'GCC', 'ASan', 'UBSan', 'WSL Ubuntu'],
      visualType: ProjectVisualType.systemsC,
      accentHex: 0xFFF59E0B,
    ),
    EngineeringProject(
      id: 'neurodaq-bci',
      indexLabel: 'PRJ-04',
      title: 'NeuroDAQ / BCI Architecture Exploration',
      period: 'Nov – Dec 2026',
      category: 'BIOSIGNALS / R&D',
      status: 'INNOVATION TRACK',
      shortSummary:
          'Researched open-source NeuroDAQ (ADS1299 + ESP32-S3) EEG hardware '
          'and non-invasive optical sensing for robotic arm control and '
          'brainwave-to-image pipelines (Huawei ICT Competition Innovation Track).',
      architectureNotes:
          'Evaluated low-noise analog front-end design around the ADS1299 '
          'paired with ESP32-S3 acquisition and non-invasive optical sensing '
          'modalities. Mapped end-to-end signal pipelines connecting raw '
          'multi-channel biosignals to downstream DSP filtering, robotic arm '
          'actuation, and generative brainwave-to-image experiments.',
      highlights: [
        'ADS1299 + ESP32-S3 EEG front-end architecture research',
        'Non-invasive optical sensing feasibility for assistive robotics',
        'Prepared concept scope for Huawei ICT Competition Innovation Track',
      ],
      tags: ['ADS1299', 'ESP32-S3', 'EEG / BCI', 'DSP', 'Optical Sensing'],
      visualType: ProjectVisualType.neuroDaqBci,
      accentHex: 0xFFA78BFA,
    ),
    EngineeringProject(
      id: 'matlab-adc',
      indexLabel: 'PRJ-05',
      title: 'Modular MATLAB ADC Simulator',
      period: '2026',
      category: 'SIGNAL PROCESSING',
      status: 'INTERACTIVE DEMO',
      shortSummary:
          'Built a modular analog-to-digital conversion simulator in MATLAB '
          'to model sampling, quantization, and signal processing concepts.',
      architectureNotes:
          'Separates waveform generation, discrete-time sampling, uniform '
          'quantization levels, and reconstruction error analysis into clean '
          'MATLAB modules. Use the interactive bit-depth slider in this demo '
          'to visualize how quantization step size and SQNR change with '
          'resolution.',
      highlights: [
        'Clean modular pipeline: Signal → Sampler → Quantizer → Error analysis',
        'Models aliasing effects, step size, and quantization noise tradeoffs',
        'Live interactive bit-depth simulation embedded right in this card',
      ],
      tags: ['MATLAB', 'DSP', 'Sampling', 'Quantization', 'Simulation'],
      visualType: ProjectVisualType.matlabAdc,
      accentHex: 0xFF38BDF8,
    ),
    EngineeringProject(
      id: 'flutter-cv-game',
      indexLabel: 'PRJ-06',
      title: 'Flutter Personal CV Site & Game Prototype',
      period: 'Dec 2026',
      category: 'CROSS-PLATFORM / UI',
      status: 'ACTIVE BUILD',
      shortSummary:
          'Developing a GitHub-hosted CV portfolio and a 2D/2.5D "Lost at Sea" '
          'horror game concept in Flutter.',
      architectureNotes:
          'Combines responsive Material 3 Flutter Web engineering with custom '
          'canvas rendering and procedural motion. The companion "Lost at Sea" '
          'prototype explores atmospheric lighting, drifting ocean waves, and '
          'sonar-inspired tension cues in 2D/2.5D.',
      highlights: [
        'Responsive Flutter Web CV portfolio deployed on GitHub Pages',
        'CustomPainter animations, interactive diagrams & theme transitions',
        '2D/2.5D "Lost at Sea" atmospheric horror game concept in Flutter',
      ],
      tags: [
        'Flutter',
        'Dart',
        'CustomPainter',
        'GitHub Pages',
        'Game Concept',
      ],
      visualType: ProjectVisualType.flutterGameCv,
      accentHex: 0xFFFB7185,
    ),
  ];

  static const List<LabItem> labs = [
    LabItem(
      title: 'Freelancer Rate & Scope-Creep Calculator v1.0',
      period: 'Dec 2026',
      category: 'COMMERCIAL PRODUCT',
      summary:
          'Built a \$15 commercial Google Sheets product for Payhip with '
          'organic launch materials for developer communities.',
      tags: ['Google Sheets', 'Payhip', 'Product Design', 'Launch Copy'],
      visualType: LabVisualType.rateCalculator,
      accentHex: 0xFF34D399,
    ),
    LabItem(
      title: 'Cybersecurity & Network Labs',
      period: 'Sep – Oct 2026',
      category: 'SECURITY / RECON',
      summary:
          'Completed penetration testing and network reconnaissance exercises '
          'on HackTheBox using Parrot OS and Nmap.',
      tags: ['HackTheBox', 'Parrot OS', 'Nmap', 'Network Recon'],
      visualType: LabVisualType.securityLabs,
      accentHex: 0xFFF59E0B,
    ),
    LabItem(
      title: 'Automation & Tooling',
      period: '2026',
      category: 'SCRIPTING / TOOLS',
      summary:
          'Created a Tampermonkey dark-mode PDF overlay userscript and an '
          'AutoHotkey color-variation PixelSearch automation macro.',
      tags: ['Tampermonkey', 'JavaScript', 'AutoHotkey', 'PixelSearch'],
      visualType: LabVisualType.automationTooling,
      accentHex: 0xFF22D3EE,
    ),
  ];

  static const List<LanguageItem> languages = [
    LanguageItem(
      name: 'Khmer',
      level: 'Native',
      detail: 'Mother tongue · Full professional fluency',
      progress: 1.0,
      accentHex: 0xFF34D399,
    ),
    LanguageItem(
      name: 'English',
      level: 'Band Score 6.5',
      detail:
          'Technical reading, documentation & international study readiness',
      progress: 6.5 / 9.0,
      accentHex: 0xFF22D3EE,
    ),
    LanguageItem(
      name: 'French',
      level: 'DELF A2',
      detail: 'In progress via ITC / Institut français du Cambodge (IFC)',
      progress: 0.42,
      accentHex: 0xFFF59E0B,
    ),
  ];
}
