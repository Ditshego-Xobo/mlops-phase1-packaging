
# Phase 1: Model Packaging and Containerisation Pipeline

## 1. Project Overview

This project refactors a monolithic fraud detection machine
learning notebook into a modular, reproducible and containerised
Python application.

The objective is to improve code maintainability, automate testing,
manage dependencies and provide a portable environment for model
training and inference.

The project uses a Random Forest classifier to identify potentially
fraudulent financial transactions.

## 2. Project Objectives

- Refactor the original notebook into reusable Python modules.
- Implement data validation and feature engineering.
- Train, evaluate and save the machine learning model.
- Implement structured prediction and error handling.
- Validate functionality through automated testing.
- Create a multi-stage Docker image.
- Run the container using a non-root user.
- Achieve a Docker image size below 500 MB.

## 3. Project Structure

```text
mlops-phase1-packaging/
├── src/
│   ├── __init__.py
│   ├── data_loader.py
│   ├── features.py
│   ├── train.py
│   └── predict.py
├── tests/
│   ├── test_features.py
│   └── test_predict.py
├── .dockerignore
├── .gitignore
├── Dockerfile
├── requirements.txt
├── requirements-dev.txt
└── README.md
```

The models directory is generated automatically during training.

## 4. Technologies Used

- Python 3.14
- NumPy
- Pandas
- Scikit-learn
- SciPy
- Joblib
- Pytest
- Docker
- Git and GitHub

## 5. Dataset

The project uses a reproducible synthetic financial transaction
dataset containing 10,000 records.

| Description | Value |
|---|---:|
| Total records | 10,000 |
| Non-fraudulent transactions | 9,926 |
| Fraudulent transactions | 74 |
| Fraud rate | 0.74% |
| Missing values | 0 |
| Training records | 8,000 |
| Testing records | 2,000 |

Data validation checks for missing columns, missing values,
invalid numerical values and invalid transaction attributes.

## 6. Feature Engineering

Two derived features are created:

- amount_log: Natural logarithm of one plus the transaction amount.
- risk_multiplier: Device risk score multiplied by the time
  since the last login.

The final model features are:

1. time_since_last_login
2. is_new_account
3. amount_log
4. risk_multiplier

The same feature engineering function is used during training
and inference to ensure consistency.

## 7. Model Training

The model uses a Random Forest classifier with the following
default configuration:

| Parameter | Value |
|---|---:|
| Number of estimators | 100 |
| Maximum depth | 10 |
| Random state | 42 |
| Training split | 80% |
| Testing split | 20% |

The trained model is saved using Joblib.

Training parameters can be configured through command-line arguments.

## 8. Model Evaluation

| Metric | Result |
|---|---:|
| Accuracy | 99.70% |
| Fraud precision | 100% |
| Fraud recall | 57% |
| Fraud F1-score | 73% |

The model correctly identified 8 of the 14 fraudulent
transactions in the testing dataset.

Although the overall accuracy is high, the dataset is highly
imbalanced. Accuracy alone is therefore insufficient to
evaluate fraud detection performance.

## 9. Local Installation

Install the project dependencies:

```bash
python -m pip install -r requirements-dev.txt
```

Train and save the model:

```bash
python -m src.train
```

Run model inference:

```bash
python src/predict.py
```

Run automated tests:

```bash
python -m pytest tests/ -v
```

On Windows, the py launcher can also be used instead of python.

## 10. Automated Testing

The project contains 18 automated tests.

| Test module | Number of tests |
|---|---:|
| Feature engineering | 8 |
| Model prediction | 10 |
| Total | 18 |

The tests validate feature calculations, feature ordering,
input validation, model loading, prediction confidence,
missing model handling and reproducible predictions.

The automated test command completed successfully during
the Docker build.

## 11. Docker Architecture

The project uses a multi-stage Docker build.

### Builder Stage

- Installs production and testing dependencies.
- Runs automated tests.
- Trains and saves the model.
- Removes unnecessary files from the production environment.
- Verifies inference after optimisation.

### Runtime Stage

- Uses a slim Python base image.
- Contains the required production dependencies.
- Includes the application scripts and trained model.
- Runs using a non-root user.
- Includes a health check and default inference command.

## 12. Build and Run Docker

Build the Docker image:

```bash
docker build -t test-model .
```

Run the model using the explicit inference command:

```bash
docker run test-model python src/predict.py
```

Run the default container command:

```bash
docker run --rm test-model
```

Check the image size:

```bash
docker images test-model
```

Verify the non-root user:

```bash
docker run --rm test-model whoami
```

Inspect the health check configuration:

```bash
docker inspect --format '{{json .Config.Healthcheck}}' test-model
```

## 13. Sample Prediction

Input transaction:

- Transaction amount: 500.00
- Time since last login: 2
- New account: 1
- Device risk score: 0.85

Observed output:

```json
{
    "status": "success",
    "prediction": 0,
    "confidence": 0.5693484557376998,
    "label": "Non-fraudulent"
}
```

Prediction 0 represents a non-fraudulent transaction.
Prediction 1 represents a fraudulent transaction.

Confidence represents the estimated probability of the
predicted class and does not guarantee correctness.

## 14. Docker Image Optimisation

| Measurement | Result |
|---|---:|
| Original disk usage | 666 MB |
| Optimised disk usage | 468 MB |
| Storage reduction | 198 MB |
| Percentage reduction | 29.73% |
| Optimised compressed content size | 108 MB |
| Target disk usage | Below 500 MB |

The image was optimised by excluding testing dependencies
from the runtime environment and removing unnecessary
library test files, cached bytecode and virtual environment
installation tooling.

The optimised image successfully executed model inference
and produced the same observed prediction as the original image.

## 15. Security and Reproducibility

- The container is configured to run as a non-root user.
- Direct production dependency versions are pinned.
- Random seeds are configured for reproducible training.
- Model paths are derived from the project directory.
- Generated models and local datasets are excluded from Git.
- Sensitive files are excluded from the Docker build context.
- The model is trained inside the Docker build environment.
- No hardcoded credentials are required.

## 16. Limitations

- The dataset is synthetic and may not represent real-world
  financial transactions.
- The dataset is highly imbalanced.
- Fraud recall is approximately 57%, meaning some fraudulent
  transactions are not detected.
- The model should not be used as the sole basis for
  real-world financial decisions.
- The health check is configured, but the one-off inference
  container normally exits before periodic health checks run.
- Image size and dependency resolution may vary across
  platforms and future builds.

## 17. Future Improvements

- Improve fraud recall through class imbalance techniques.
- Evaluate the model using real-world transaction data.
- Implement model monitoring and data drift detection.
- Introduce continuous integration and automated deployment.
- Add a REST API for real-time model inference.

## 18. Conclusion

The original monolithic notebook was successfully refactored
into a modular machine learning pipeline.

The project supports automated testing, model serialisation,
structured inference and multi-stage Docker containerisation.

The optimised Docker image achieved a measured disk usage
of 468 MB, meeting the target of below 500 MB.

Both the Docker build and explicit inference commands
completed successfully.
