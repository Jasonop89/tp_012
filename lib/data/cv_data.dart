import 'package:flutter/material.dart';

enum ProjectVisualType {
  espHomeIr,
  fastApiLinux,
  systemsC,
  neuroDaqBci,
  matlabAdc,
  flutterGameCv,
}

class ContactLink {
  const ContactLink({
    required this.label,
    required this.value,
    required this.icon,
    this.isPlaceholder = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool isPlaceholder;
}

class EngineeringProject {
  const EngineeringProject({
    required this.indexLabel,
    required this.title,
    required this.period,
    required this.category,
    required this.shortSummary,
    required this.architectureNotes,
    required this.highlights,
    required this.tags,
    required this.visualType,
  });

  final String indexLabel;
  final String title;
  final String period;
  final String category;
  final String shortSummary;
  final String architectureNotes;
  final List<String> highlights;
  final List<String> tags;
  final ProjectVisualType visualType;
}

class LabItem {
  const LabItem({
    required this.title,
    required this.period,
    required this.category,
    required this.summary,
    required this.tags,
  });

  final String title;
  final String period;
  final String category;
  final String summary;
  final List<String> tags;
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

class LanguageItem {
  const LanguageItem({
    required this.name,
    required this.level,
    required this.detail,
  });

  final String name;
  final String level;
  final String detail;
}

class ProfileData {
  const ProfileData._();

  // TODO: Replace placeholder name and contact details with your real info.
  static const String name = 'Ouk Liheng';
  static const String targetTitle =
      'Telecommunication & Network Engineering Undergraduate | '
      'Embedded, Systems & Software Engineer';
  static const String location =
      'Phnom Penh, Cambodia (UTC+7 — open to local internships & remote roles)';
  static const String shortLocation = 'Phnom Penh, Cambodia';
  static const String timezone = 'UTC+7';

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

  static const String university = 'Institute of Technology of Cambodia (ITC)';
  static const String universityLocation = 'Phnom Penh, Cambodia';
  static const String degree =
      'B.Eng. in Telecommunication and Network Engineering (formerly GTR)';
  static const String currentYear = 'Year 4, Semester 1';
  static const String gpaGoal =
      "Cumulative GPA > 3.5 / 4.0 (preparing for international Master's applications)";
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

  static const List<EngineeringProject> projects = [
    EngineeringProject(
      indexLabel: 'PRJ-01',
      title: 'ESPHome IR Climate Controller',
      period: 'Sep – Oct 2026',
      category: 'EMBEDDED / IOT',
      shortSummary:
          'Self-hosted IoT device on ESP32-C6 DevKitC-1 + TSAL6100 IR LED '
          'integrated with Home Assistant OS and Mosquitto MQTT for zero-cloud '
          'local appliance control.',
      architectureNotes:
          'Eliminates vendor cloud dependencies by routing climate control '
          'commands over a local LAN broker (Mosquitto MQTT) between Home '
          'Assistant OS and an ESPHome node running on the ESP32-C6 DevKitC-1. '
          'Commands modulate a 38 kHz carrier through a TSAL6100 IR LED for '
          'deterministic local appliance control.',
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
    ),
    EngineeringProject(
      indexLabel: 'PRJ-02',
      title: 'FastAPI Persistent Service on Linux VM',
      period: 'Jan 2026',
      category: 'LINUX / BACKEND',
      shortSummary:
          'Deployed a Python FastAPI web application as a persistent systemd '
          'service inside a Linux VirtualBox VM accessible from Windows.',
      architectureNotes:
          'Configured a Linux guest inside VirtualBox with host-to-guest '
          'networking so the Windows host accesses live HTTP endpoints. '
          'Wrapped the ASGI server in a managed systemd unit for automatic '
          'startup, restarts, and journald logging.',
      highlights: [
        'Persistent background lifecycle managed via systemd service unit',
        'Cross-OS networking configured between Windows host and VirtualBox VM',
        'Structured Python FastAPI backend accessible from Windows',
      ],
      tags: ['Python', 'FastAPI', 'Linux', 'systemd', 'VirtualBox'],
      visualType: ProjectVisualType.fastApiLinux,
    ),
    EngineeringProject(
      indexLabel: 'PRJ-03',
      title: 'Systems Programming in C (6-Month Roadmap)',
      period: 'Dec 2026 – Present',
      category: 'LOW-LEVEL SYSTEMS',
      shortSummary:
          'Building low-level C fundamentals inside WSL Ubuntu using GCC with '
          'AddressSanitizer and UndefinedBehaviorSanitizer (e.g., my_strlen '
          'and memory layout labs).',
      architectureNotes:
          'Structured 6-month deliberate practice focused on pointers, memory '
          'segments (text/data/bss/heap/stack), manual string routines such as '
          'my_strlen, and strict compile-time/runtime verification using GCC '
          'with ASan and UBSan inside WSL Ubuntu.',
      highlights: [
        'WSL Ubuntu + GCC workflow with ASan & UBSan enabled by default',
        'Memory layout exploration across stack, heap, BSS, data, and text',
        'Ground-up standard library exercises including pointer-based my_strlen',
      ],
      tags: ['C', 'GCC', 'ASan', 'UBSan', 'WSL Ubuntu'],
      visualType: ProjectVisualType.systemsC,
    ),
    EngineeringProject(
      indexLabel: 'PRJ-04',
      title: 'NeuroDAQ / BCI Architecture Exploration',
      period: 'Nov – Dec 2026',
      category: 'BIOSIGNALS / R&D',
      shortSummary:
          'Researched open-source NeuroDAQ (ADS1299 + ESP32-S3) EEG hardware '
          'and non-invasive optical sensing for robotic arm control and '
          'brainwave-to-image pipelines (Huawei ICT Competition Innovation Track).',
      architectureNotes:
          'Evaluated low-noise analog front-end design around the ADS1299 '
          'paired with ESP32-S3 acquisition and non-invasive optical sensing '
          'modalities. Mapped end-to-end pipelines connecting raw biosignals '
          'to DSP filtering, robotic arm actuation, and brainwave-to-image '
          'concepts.',
      highlights: [
        'ADS1299 + ESP32-S3 EEG front-end architecture research',
        'Non-invasive optical sensing feasibility for robotic arm control',
        'Prepared for Huawei ICT Competition Innovation Track',
      ],
      tags: ['ADS1299', 'ESP32-S3', 'EEG / BCI', 'DSP', 'Optical Sensing'],
      visualType: ProjectVisualType.neuroDaqBci,
    ),
    EngineeringProject(
      indexLabel: 'PRJ-05',
      title: 'Modular MATLAB ADC Simulator',
      period: '2026',
      category: 'SIGNAL PROCESSING',
      shortSummary:
          'Built a modular analog-to-digital conversion simulator in MATLAB '
          'to model sampling, quantization, and signal processing concepts.',
      architectureNotes:
          'Separates waveform generation, discrete-time sampling, uniform '
          'quantization levels, and reconstruction error analysis into clean '
          'MATLAB modules to study sampling, aliasing, and quantization noise.',
      highlights: [
        'Clean modular pipeline: Signal → Sampler → Quantizer → Analysis',
        'Models sampling rate, quantization step size, and noise tradeoffs',
        'Built directly around core telecommunication & DSP coursework',
      ],
      tags: ['MATLAB', 'DSP', 'Sampling', 'Quantization', 'Simulation'],
      visualType: ProjectVisualType.matlabAdc,
    ),
    EngineeringProject(
      indexLabel: 'PRJ-06',
      title: 'Flutter Personal CV Site & Game Prototype',
      period: 'Dec 2026',
      category: 'CROSS-PLATFORM / UI',
      shortSummary:
          'Developing a GitHub-hosted CV portfolio and a 2D/2.5D "Lost at Sea" '
          'horror game concept in Flutter.',
      architectureNotes:
          'Combines responsive Material 3 Flutter Web engineering with smooth '
          'scroll-driven frame animations. The companion "Lost at Sea" concept '
          'explores atmospheric 2D/2.5D horror presentation in Flutter.',
      highlights: [
        'GitHub-hosted Flutter Web CV portfolio with scroll animation',
        'Smooth 96-frame preloaded canvas animation with crossfading',
        '2D/2.5D "Lost at Sea" horror game concept in Flutter',
      ],
      tags: ['Flutter', 'Dart', 'GitHub Pages', 'Game Concept'],
      visualType: ProjectVisualType.flutterGameCv,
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
    ),
    LabItem(
      title: 'Cybersecurity & Network Labs',
      period: 'Sep – Oct 2026',
      category: 'SECURITY / RECON',
      summary:
          'Completed penetration testing and network reconnaissance exercises '
          'on HackTheBox using Parrot OS and Nmap.',
      tags: ['HackTheBox', 'Parrot OS', 'Nmap', 'Network Recon'],
    ),
    LabItem(
      title: 'Automation & Tooling',
      period: '2026',
      category: 'SCRIPTING / TOOLS',
      summary:
          'Created a Tampermonkey dark-mode PDF overlay userscript and an '
          'AutoHotkey color-variation PixelSearch automation macro.',
      tags: ['Tampermonkey', 'JavaScript', 'AutoHotkey', 'PixelSearch'],
    ),
  ];

  static const List<LanguageItem> languages = [
    LanguageItem(
      name: 'Khmer',
      level: 'Native',
      detail: 'Mother tongue · Full professional fluency',
    ),
    LanguageItem(
      name: 'English',
      level: 'Band Score 6.5',
      detail:
          'Technical reading, documentation & international study readiness',
    ),
    LanguageItem(
      name: 'French',
      level: 'DELF A2',
      detail: 'In progress via ITC / Institut français du Cambodge (IFC)',
    ),
  ];
}
