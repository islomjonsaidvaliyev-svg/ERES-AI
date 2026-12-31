# ERES agent instructions

Before editing ERES, classify the task and load the relevant project-local skills:
- Any screen/theme/layout redesign: `.agents/skills/anti-slop-ui/SKILL.md`, `.agents/skills/mobile-design/SKILL.md`, `.agents/skills/eres-design-system/SKILL.md`.
- Flutter implementation: `.agents/skills/ui-flutter/SKILL.md` and `.agents/skills/eres-flutter-ui/SKILL.md`.
- Motion/animation: `.agents/skills/ui-motion/SKILL.md`, `.agents/skills/ui-cinematic-motion/SKILL.md`, `.agents/skills/eres-motion/SKILL.md`.
- Accessibility/responsive: `.agents/skills/ui-accessibility/SKILL.md`, `.agents/skills/ui-layout-responsive/SKILL.md`.
- Visual audit: `.agents/skills/ui-visual-critic/SKILL.md`, `.agents/skills/ui-visual-qa/SKILL.md`.
- Tool/package selection: `.agents/skills/ui-tool-discovery/SKILL.md`.

Preserve existing functionality unless the user explicitly authorizes behavior changes. Do not claim a skill, tool, test, screenshot review, physical-device run, or FPS result unless actually completed. Review the full diff and run formatter, analyzer, tests and build where available. Report unverified items clearly.
