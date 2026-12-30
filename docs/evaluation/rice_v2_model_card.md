# AgroCare AI V2 — Rice Specialist Candidate

**Status:** experimental, field validation pending. Disabled by default.

## Data and training

- Rice source: [Mendeley Data, version 1](https://doi.org/10.17632/t46kkgh2yw.1).
- 1,701 original images audited; exact duplicates and mixed-label duplicate groups excluded.
- Group-aware split: 1,151 train, 247 validation, 246 held-out test images.
- Eight categories: Bacterial Leaf Blight, Brown Spot, Healthy Rice Leaf, Leaf Blast, Leaf scald, Narrow Brown Leaf Spot, Rice Hispa, Sheath Blight.
- ImageNet transfer learning and fine-tuning. EfficientNetV2B0 and B2 compared on validation; B2 alone selected by validation loss.
- B2 input: 260 × 260 RGB, EXIF transpose, aspect-ratio-preserving Lanczos padding (black), pixel range 0–255, embedded preprocessing.
- Stage 2 checkpoint selected by minimum validation loss (epoch 12). Temperature 1.024648847700058 and confidence threshold 0.80 selected on reused validation data before holdout evaluation.

## Evaluation

| Metric | Validation | Held-out test |
| --- | ---: | ---: |
| Images | 247 | 246 |
| Overall accuracy | 83.81% | 83.33% |
| Macro F1 | 83.16% | 81.64% |
| Accepted predictions | 168 | 161 |
| Coverage | 68.02% | 65.45% |
| Accuracy among accepted predictions | 96.43% | 97.52% |

The test had 205 correct top-1 predictions overall. At the locked threshold, 157 of 161 accepted predictions were correct, four were incorrect and 85 were rejected. **97.52% is conditional accuracy, not overall test accuracy.** The holdout used the same dataset source and identified duplicate groups were kept within splits. It is not an independent field dataset, nor proof that all near duplicates were detected. Leaf scald recall was 50.00%; Narrow Brown Leaf Spot recall was 64.71%.

See the immutable [holdout report](rice_v2_independent_test.json) for all class metrics and confusion matrix. Report SHA256: `a550851398f873e89c1c212c6066c9b87f8930b88a1340f37c755985813b1e19`. The evaluated candidate manifest SHA256 is `a290e8e783d128eec1bad08f1c60479b8af4320b2fddef62042e811378ff63bc`.

## Experimental API

An authenticated multipart POST to `/api/detect` with `crop_mode=rice` selects the rice preview only if `AGROCARE_RICE_ENABLED=1` and `AGROCARE_RICE_MODEL_ROOT` names an absolute directory outside the repository containing the verified candidate. Production mode cannot opt in. The default legacy mode (or `crop_mode=v1`) uses the original inference, recommendation, persistence and report pipeline.

Rice previews return HTTP 200 with a possible match or an uncertain result, `review_required: true`, and `saved: false`. No rice scan persistence, automated treatment guidance or pesticide recommendations are available. This closed-set classifier does not verify that a photo is of rice, recognize arbitrary crops or detect every rice condition. Even high-confidence matches need expert confirmation; field validation is pending.

Model weights, training images, credentials and deployment paths are not distributed in Git.
