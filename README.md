# AM400 Multimodal Monitoring

Real-time process monitoring system for a Renishaw AM400 Laser Powder Bed Fusion (LPBF) 3D printer. The project covers force-sensor data acquisition, threshold-based anomaly detection with automated alerting for early fault detection, camera-based image capture, and quantitative post-process image analysis using Fiji/ImageJ.

## System Overview

```
Renishaw AM400 LPBF Printer
         |
         |-----------------------------+
         |                            |
Force Sensors (dual channel)   Camera (IDS NXT rio_rome)
         |                            |
         v                            v
   Monitoring.ipynb           Raw image dataset
   - Sensor acquisition       - 12,000+ timestamped frames
   - Anomaly detection                |
   - Automated alerting               v
   - Early fault detection    Fiji Image Processing
                              |                   |
                              v                   v
                       Edge Detection        Pore Analysis
                       (Edges_.ijm)         (Macro.ijm)
                       brightness stats     pore count, area%,
                       (Avg_brightness_     aspect ratio,
                        macro.ijm)          circularity
```

## Repository Structure

```
AM400-Multimodal-Monitoring/
├── sensor_monitoring/
│   └── Monitoring.ipynb              - Real-time force sensor monitoring
└── fiji_image_processing/
    ├── edge_detection/
    │   ├── Edges_.ijm                - Batch edge detection macro
    │   └── Avg_brightness_macro.ijm  - Batch brightness statistics macro
    └── pore_analysis/
        └── Macro.ijm                 - Pore quantification macro
```

## Components

### 1. Sensor Monitoring

Real-time force-sensor acquisition and anomaly detection for the Renishaw AM400 LPBF process. The notebook continuously polls a live CSV log from two Kraft-Sensors (left/right channels), parses German-locale decimal formatting, and flags readings that exceed a configurable threshold (default: 1000 N) as anomalies. Detected events trigger an automated alert for early fault detection before process failure.

Two alert implementations are provided:

- **Implementation A (email):** Sends automated alert emails via SendGrid for immediate notification. Requires internet access and a SendGrid API key set as the environment variable `SENDGRID_API_KEY`.
- **Implementation B (file log):** Writes anomaly events to `alarm_log.txt`. Works fully offline and is suitable for restricted lab network environments.

**CSV format expected (semicolon-delimited):**

| Column | Description |
|--------|-------------|
| Date | Measurement date |
| Time | Measurement time |
| Elapsed (ms) | Elapsed time since start |
| Kraft-Sensor links | Left channel force (N) |
| Kraft-Sensor rechts | Right channel force (N) |
| Gesamtkraft | Total force (N) |
| Spitze Gesamtkraft | Peak total force (N) |
| Feuchtigkeitssensor | Humidity sensor reading |

**Setup:**

```bash
pip install pandas sendgrid
```

Set credentials via environment variables (do not hardcode):

```bash
export SENDGRID_API_KEY="your-key-here"
export SENDER_EMAIL="sender@example.com"
export RECEIVER_EMAIL="receiver@example.com"
```

Update `CSV_FILE` and `LOG_FILE` paths in the Configuration cell, then run the desired implementation cell.

### 2. Fiji Image Processing

#### Edge Detection

Batch processes a folder of images through Fiji's Find Edges filter and saves results as JPEGs. A companion macro computes per-image average brightness and standard deviation and exports them to CSV.

**How to run:**
1. Open Fiji (ImageJ)
2. `Plugins > Macros > Run...` and select `Edges_.ijm` or `Avg_brightness_macro.ijm`
3. Select the input folder when prompted, then the output folder

#### Pore Analysis

Quantifies pore structure in material cross-section images. The user manually draws an ROI on the first image; that ROI is saved and reapplied to all subsequent images. Each image is thresholded to binary and particle analysis extracts pore metrics.

**Output CSV columns:**

| Column | Description |
|--------|-------------|
| Filename | Image file name |
| PoreCount | Number of detected pores |
| PoreArea% | Pore area as percentage of ROI area |
| AvgAspectRatio | Mean aspect ratio of detected pores |
| AvgCircularity | Mean circularity (0=line, 1=circle) |

**How to run:**
1. Open Fiji
2. `Plugins > Macros > Run...` and select `Macro.ijm`
3. Select the folder containing images when prompted
4. Draw the ROI on the first image and click OK

**Note:** The scale is calibrated at 700 pixels = 1 mm. Adjust the `Set Scale` step in `Macro.ijm` if your images use a different calibration.

## Experimental Context

Experiments were conducted on a Renishaw AM400 LPBF 3D printer using CuCrZr (chromium-zirconium-copper) thermosink samples with 30 micrometer layer density. Camera data was captured using an IDS NXT rio_rome industrial camera (model RS18064C-HQ).

## Dependencies

| Tool | Purpose |
|------|---------|
| Python 3 + pandas | Sensor CSV parsing and monitoring loop |
| sendgrid | Email alert delivery |
| Fiji (ImageJ distribution) | Batch image processing and analysis |

---

**Acknowledgement:** This work was carried out at Fraunhofer Institute for Material and Beam Technology IWS, Dresden.
<!-- _ka:4 -->
