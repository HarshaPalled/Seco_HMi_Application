---
pipeline_tag: object-detection
---
## Face Detection – FOMO Object Detection

For face detection we use a single quantized TFLite model optimized for constrained devices:

**Face Detection**  
- **Model:** `fomo_face_detect_int8_quant.tflite`  
- **Source:** Edge Impulse FOMO Object Detection  
- **Description:**  
  A quantized FOMO-based TFLite model trained on a public faces dataset via Edge Impulse. Encapsulated in an `.eim` impulse (see [Edge Impulse public project](https://studio.edgeimpulse.com/public/715438/live)), it localizes one or more faces in an input RGB image.  

### ℹ️ Model Types
- **float32:** Uses 32-bit floating point precision. These models offer higher numerical accuracy and are generally easier to debug, but are larger in size and require more compute resources.

- **int8 (Quantized):** Uses 8-bit integer precision. These models are optimized for edge deployment with smaller file sizes and faster inference, especially on hardware that supports quantized operations. They may have slightly reduced accuracy compared to float32.

#### 🖥️ x86 CPU (Desktop/Server)
Models designed to run on x86 architecture using the CPU:

- ei_fomo_face_detection_tflite_float32.eim
- ei_fomo_face_detection_tflite_int8_quant.eim

##### 🧠 AARCH64 CPU (Linux-based Edge Devices)
Models optimized for AARCH64 Linux platforms using the CPU:

- ei_fomo_face_detection_tflite_float32_aarch64.eim
- ei_fomo_face_detection_tflite_int8_quant_aarch64.eim

##### ⚡ AARCH64 with QNN (NPU Acceleration)
Models built for AARCH64 Linux devices leveraging Qualcomm's QNN libraries for NPU acceleration:

- ei_fomo_face_detection_tflite_float32_qnn.eim
- ei_fomo_face_detection_tflite_int8_quant_aarch64_qnn.eim



#### Reference

- Edge Impulse Fast Objects More Objects (FOMO) object detection for constrained devices:  
  https://docs.edgeimpulse.com/docs/edge-impulse-studio/learning-blocks/object-detection/fomo-object-detection-for-constrained-devices