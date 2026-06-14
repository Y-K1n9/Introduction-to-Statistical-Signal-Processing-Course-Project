# Introduction to Statistical Signal Processing – Final Project

## Overview

This repository contains the implementation and analysis of three adaptive signal processing problems completed as part of the **Introduction to Statistical Signal Processing** course at the International Institute of Information Technology, Hyderabad (IIIT-H).

The project explores the application of adaptive filtering techniques for:

1. **ECG Signal Denoising using Adaptive Line Enhancement (ALE)**
2. **Unknown System Identification using SDAF and RLS Filters**
3. **Audio Compression using Auto-Regressive (AR) Modeling and NLMS**

All implementations are developed in MATLAB and focus on practical applications of adaptive filtering, estimation theory, and statistical signal processing.

---

## Team Members

* Monishram Selvaraj (2024102076)
* Neel Rajesh (2024102007)
* Yogesh Krishna (2024102035)

---

# Problem 1: ECG Noise Cancellation using ALE

## Objective

Two ECG signals corrupted by noise are provided without any external noise reference. The goal is to perform single-channel denoising using an Adaptive Line Enhancer (ALE).

## Methodology

* Implemented an ALE structure using a delayed version of the noisy signal as the reference.
* Used the Normalized Least Mean Squares (NLMS) adaptive algorithm.
* Investigated:

  * Effect of delay parameter (k_0)
  * Effect of filter order (p)
  * Relative denoising difficulty of the two ECG signals

## Key Observations

* Larger delay values improve decorrelation of broadband noise.
* Filter performance improves significantly as order increases from 2 to approximately 10.
* Signal 1a was found to be easier to denoise due to stronger temporal correlation and more favorable noise characteristics.

---

# Problem 2: Unknown System Approximation

## Objective

Approximate an unknown discrete-time system using a causal FIR filter of order (p = 5) given only its input and output signals.

## Implemented Methods

### SDAF (Wiener-Hopf Solution)

* Estimated autocorrelation and cross-correlation matrices.
* Solved Wiener-Hopf equations to obtain optimal fixed coefficients.

### Recursive Least Squares (RLS)

* Implemented adaptive RLS filtering.
* Evaluated multiple forgetting factors ($\lambda$).
* Selected the optimal ($\lambda$) based on steady-state MSE.

## Analysis Performed

* Learning curves for different forgetting factors
* Filter coefficient evolution over time
* Reconstruction accuracy versus time
* Accuracy versus filter order ((p = 1) to (10))

## Key Findings

* RLS consistently achieved lower steady-state error than SDAF.
* Optimal forgetting factor was approximately ($\lambda$ = 0.99).
* Filter order (p = 5) provided a good trade-off between accuracy and stability.

---

# Problem 3: Audio Compression using AR Modeling

## Objective

Compress an audio signal by learning an Auto-Regressive (AR) model using a portion of the signal and predicting the remainder.

## Methodology

* Divided the audio into (M = 5) equal segments.
* Used the first (10%) of each segment for training.
* Learned AR parameters using the NLMS algorithm.
* Predicted the remaining (90%) of the signal.

## Compression Metric

Compression Gain:

G = ||y|| / ||y - ŷ||

where:

* y = original signal
* ŷ = predicted signal

## Experiments

### Filter Length Analysis

* Evaluated AR model orders from 1 to 40.
* Measured average compression gain.

### Segmentation Analysis

Studied the effect of:

* Number of segments (M)
* Learning percentage (N)

using a two-dimensional parameter sweep.

## Key Findings

* Compression gain initially increases with filter order.
* Optimal AR order was found to be approximately 11.
* Higher training percentages improve prediction quality.
* Excessive segmentation reduces available training data and degrades performance.

---

# Algorithms Used

* LMS
* NLMS
* Adaptive Line Enhancer (ALE)
* Wiener-Hopf Solution (SDAF)
* Recursive Least Squares (RLS)
* Auto-Regressive (AR) Modeling

---

# Repository Structure

## Repository Structure

```text
.
├── Q1
│   ├── Q1.m
│   ├── Signal1a.mat
│   └── Signal1b.mat
│
├── Q2
│   ├── q2.m
│   ├── Signal2.mat
│   ├── Part1_SDAF.png
│   ├── Part2_Lambda_Analysis.png
│   ├── Part3_Coefficients_vs_Time.png
│   ├── Part4_Accuracy_vs_Time.png
│   └── Part5_Accuracy_vs_FilterOrder.png
│
├── Q3
│   ├── Q3.m
│   ├── run_nlms.m
│   ├── Signal3.wav
│   ├── Q3(a).png
│   └── Q3(b).png
│
└── README.md
```

### Folder Description

#### Q1 – ECG Denoising using ALE

Contains MATLAB implementation of Adaptive Line Enhancement (ALE) using NLMS for denoising two noisy ECG signals without an external noise reference.

#### Q2 – System Identification using SDAF and RLS

Contains implementations of Wiener-Hopf (SDAF) and Recursive Least Squares (RLS) algorithms for approximating an unknown system. Includes generated plots for coefficient evolution, learning curves, and approximation accuracy analysis.

#### Q3 – Audio Compression using AR Modeling

Contains NLMS-based autoregressive prediction framework for audio compression along with compression gain analysis and parameter studies on segmentation and training percentage.


---

# Tools and Software

* MATLAB
* Signal Processing Toolbox
* Adaptive Filtering Techniques
* Statistical Signal Processing Methods

---

# Learning Outcomes

This project demonstrates:

* Adaptive noise cancellation without reference signals
* FIR system identification using optimal and adaptive methods
* Recursive adaptive filtering
* Practical use of RLS and LMS-family algorithms
* Predictive coding and compression using AR models
* Performance evaluation using SNR, MSE, and Compression Gain metrics

---

## Course

Introduction to Statistical Signal Processing

International Institute of Information Technology Hyderabad (IIIT-H)
