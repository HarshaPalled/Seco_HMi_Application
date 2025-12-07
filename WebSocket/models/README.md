# Wakeword Detection Models

## Files Description

The pipeline for wakeword detection uses two TensorFlow Lite models for preprocessing raw audio:
1. **melspectrogram.tflite**: Converts raw audio into mel-spectrogram features
2. **embedding_model.tflite**: Transforms mel-spectrograms into audio embeddings suitable for detection

Then the audio embeddings can be effectively pass as input to the wakeword detection model. In the _wakewords/_ directory you can find some examples of wakeword detection models:
1. **no_thank_you.tflite**: It listens for the wakeword _"no, thank you"_
2. **show_me_the_report.tflite**: It listens for the wakeword _"show me the report"_
3. **give_me_the_temperature.tflite**: It listens for the wakeword _"give me the temperature"_ 


