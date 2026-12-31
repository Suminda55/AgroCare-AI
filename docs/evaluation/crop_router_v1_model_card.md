# AgroCare AI V2 - Crop Router V1

## Model overview

- Architecture: EfficientNetV2B0
- Task: Automatic crop identification
- Supported crops: 15
- Input: 224 x 224 RGB
- Training images: 24,582
- Validation images: 5,694
- Selected checkpoint: Stage 2, epoch 8
- Confidence calibration: Temperature scaling
- Temperature: 0.8972027003827503
- Provisional confidence threshold: 0.97

## Evaluation

| Metric | Result |
|---|---:|
| Stage 1 validation accuracy | 94.96% |
| Stage 2 validation accuracy | 99.32% |
| Stage 2 validation macro F1 | 99.16% |
| Held-out test images | 5,682 |
| Overall test accuracy | 99.032% |
| Accepted prediction accuracy | 99.9264% |
| Coverage | 95.6353% |
| Incorrect accepted predictions | 4 |
| Rejected predictions | 248 |
| Rice crop identification accuracy | 100% (246/246) |

## Integrity and limitations

The PlantVillage and Rice evaluation partitions were
group-separated from training and validation.

Stage 2 training encountered a non-finite loss at epoch 9.
The verified epoch 8 checkpoint was retained. The invalid
last checkpoint is excluded from the deployment candidate.

These are same-source held-out evaluation results.
External field validation and unknown-crop rejection testing
remain pending. Raspberry test recall and coverage were
86.49% and 40.54%, respectively.

The reported accuracy measures crop identification, not
plant disease identification. Confidence is not a guarantee
that an image belongs to a supported crop.

Production automatic routing remains pending validation
and integration testing.
