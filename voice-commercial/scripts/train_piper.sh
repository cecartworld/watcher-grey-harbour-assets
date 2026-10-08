#!/bin/bash
# (john-2599-clean.ckpt = john-2599.ckpt with weights + optimizer state only, epoch reset to 0.)
# Fine-tune Piper (piper1-gpl 1.8.0, VITS medium 22.05 kHz) on Group A, starting from the public-domain
# en_US john-medium checkpoint (LibriVox, public domain; itself fine-tuned from public-domain kristin).
cd /workspace/watcher-grey-harbour/voice-commercial/piper
exec /workspace/tools/tts-commercial/piper-venv/bin/python -m piper.train fit \
  --data.voice_name watcher \
  --data.csv_path dataset/metadata.csv \
  --data.audio_dir dataset/wav \
  --model.sample_rate 22050 \
  --data.espeak_voice en-us \
  --data.cache_dir cache \
  --data.config_path train/en_US-watcher-medium.onnx.json \
  --data.batch_size ${BATCH:-8} \
  --data.num_workers 1 \
  --trainer.accelerator cpu \
  --trainer.devices 1 \
  --trainer.precision 32 \
  --trainer.max_epochs ${EPOCHS:-3000} \
  --trainer.log_every_n_steps 5 \
  --trainer.default_root_dir train \
  --ckpt_path /workspace/tools/tts-commercial/models/piper-john-medium/john-2599-clean.ckpt
