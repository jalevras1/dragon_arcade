#!/usr/bin/env python3
"""Run 50 mobile boss viewport and player identity guard."""
from pathlib import Path
from hashlib import sha256

root = Path(__file__).resolve().parents[1]
game = (root / 'lib/game/dragon_lunaryvell_game.dart').read_text()
fx = (root / 'lib/game/boss_encounter_fx.dart').read_text()
shell = (root / 'lib/ui/dragon_shell.dart').read_text()
test = (root / 'test/run50_boss_viewport_test.dart').read_text()
story_path = root / 'lib/game/run47_cinematic_story.dart'
rules_path = root / 'lib/game/boss_encounter_rules.dart'

# Campaign is expressly frozen this run, and all five previously tested
# attack-pattern definitions and official dragon identities stay intact.
assert sha256(story_path.read_bytes()).hexdigest() == (
    '27344a5daacbb690b3b536e565b778abb9b359cef72e51fec7328f7d9347d965')
assert sha256(rules_path.read_bytes()).hexdigest() == (
    '973760f30393f8ae8897a9131bcdfbc8d777951f54731fef2b885d7e82e4fb83')

for token in ('statusPlateForWidth(', 'final centerX = battlefieldWidth * .43;',
              'return Rect.fromLTWH(centerX - width / 2 - 7, 53, width + 14, 46);',
              'const top = 60.0;', 'static void drawCharge('):
    assert token in fx, f'Missing boss viewport requirement: {token}'
assert 'battlefieldWidth * .80' not in fx
assert 'const top = 94.0;' not in fx
assert 'y: size.y * .37' in game
assert 'opacity: .73 * (_bossIntroRemaining > 0' in game

player = game.split('final path = Path()', 1)[1].split(
    'if (_waveBannerRemaining > 0', 1)[0]
assert 'final dragonOpacity = _playerInvulnerable > 0' in player
assert 'opacity: dragonOpacity' in player
assert 'canvas.drawPath(path, Paint()..color = const Color(0x88FFFFFF));' not in player
assert 'canvas.drawCircle(Offset(_playerX' not in player
assert 'canvas.drawArc(Rect.fromCircle(center: Offset(_playerX' not in player
assert 'if (!state.bossActive && state.wave <= 3)' in shell
assert "'BOSS INBOUND'" not in shell
assert 'boss ribbon stays above boss' in test
print('RUN50_STATIC_QA_PASS — compact unobstructed boss ribbon, actual dragon '
      'art during immunity, no duplicate boss warning, campaign frozen')
