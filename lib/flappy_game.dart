import 'dart:math';

import 'package:flame_audio/flame_audio.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/material.dart';

class FlappyGame extends FlameGame with TapDetector {
  // bird
  double birdY = 300;
  double velocity = 0;
  final double gravity = 900;
  final double jumpForce = -300;

  // pipe
  double pipeX = 400;
  double pipeGap = 180;
  double pipeHeight = 180;

  late Sprite backgroundSprite;
  late Sprite birdSprite;
  late Sprite spikeupSprite;
  late Sprite spikedownSprite;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    backgroundSprite = await loadSprite('background.png');
    birdSprite = await loadSprite('bird.png');
    spikeupSprite = await loadSprite('spikeup.png');
    spikedownSprite = await loadSprite('spikedown.png');

    await FlameAudio.audioCache.loadAll([
      'jump.mp3', 
      'die.mp3',
      'coin.mp3',
      ]);
  }

  int score = 0;
  bool gameOver = false;

  @override
  void update(double dt) {
    super.update(dt);

    if (gameOver) return;

    velocity += gravity * dt;
    birdY += velocity * dt;

    pipeX -= 200 * dt;

    if (pipeX < -80) {
      pipeX = size.x;
      pipeHeight = Random().nextDouble() * 250 + 50;
      score++;
      FlameAudio.play('coin.mp3');
    }

    if (birdY < 0 || birdY > size.y - 36) {
      gameOver = true;
      FlameAudio.play('die.mp3');
    }

    if (pipeX < 120 && pipeX + 80 > 80) {
      if (birdY < pipeHeight || birdY + 36 > pipeHeight + pipeGap) {
        gameOver = true;
        FlameAudio.play('die.mp3');}
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // background
    backgroundSprite.renderRect(
      canvas,
      Rect.fromLTWH(0, 0, size.x, size.y),
    );

    // bird
    birdSprite.render(
      canvas,
      position: Vector2(80, birdY),
      size: Vector2(60, 100),
    );

    // pipe atas
    spikedownSprite.render(
      canvas,
      position: Vector2(pipeX, 0),
      size: Vector2(180, pipeHeight),
    );

    // pipe bawah
    spikeupSprite.render(
      canvas,
      position: Vector2(pipeX, pipeHeight + pipeGap),
      size: Vector2(180, size.y - (pipeHeight + pipeGap)),
    );

    _drawText(canvas, 'Score: $score', 20, 20);

    if (gameOver) {
      _drawText(canvas, 'Game Over', size.x / 2 - 80, size.y / 2);
      _drawText(canvas, 'Tap to Restart', size.x / 2 - 100, size.y / 2 + 40);
    }
  }

  @override
  void onTapDown(TapDownInfo info) {
    if (gameOver) {
      resetGame();
    } else {
      velocity = jumpForce;
      FlameAudio.play('jump.mp3');
    }
  }

  void resetGame() {
    birdY = 300;
    velocity = 0;
    pipeX = size.x;
    score = 0;
    gameOver = false;
  }

  void _drawText(Canvas canvas, String text, double x, double y) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(x, y));
  }
}
