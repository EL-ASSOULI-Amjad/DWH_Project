import csv
import random
from datetime import datetime, timedelta

# ============================================
# CONFIGURATION
# ============================================
NUM_SENSORS = 10
START_DATE = datetime(2025, 11, 1)
END_DATE = datetime(2026, 3, 31)

districts = ["Downtown", "Uptown", "Suburbs", "Industrial Park", "University Campus"]
intersection_types = ["Four-Way", "Roundabout", "T-Junction", "Highway Exit"]

# Multiple models with active date ranges
MODELS = [
    {"Model_ID": "TRF-V1.0", "Version_Number": "v1.0", "Algorithm_Type": "Random Forest",     "Deployment_Date": "2025-11-01", "End_Date": datetime(2025, 12, 1),  "Status": "Deprecated"},
    {"Model_ID": "TRF-V1.1", "Version_Number": "v1.1", "Algorithm_Type": "Random Forest",     "Deployment_Date": "2025-12-01", "End_Date": datetime(2026, 1, 15),  "Status": "Deprecated"},
    {"Model_ID": "TRF-V1.2", "Version_Number": "v1.2", "Algorithm_Type": "Gradient Boosting", "Deployment_Date": "2026-01-15", "End_Date": datetime(2026, 2, 15),  "Status": "Retrained"},
    {"Model_ID": "TRF-V2.0", "Version_Number": "v2.0", "Algorithm_Type": "Gradient Boosting", "Deployment_Date": "2026-02-15", "End_Date": datetime(2026, 4, 1),   "Status": "Active"},
]

def get_model_for_date(current_date):
    for model in MODELS:
        if datetime.strptime(model["Deployment_Date"], "%Y-%m-%d") <= current_date < model["End_Date"]:
            return model["Model_ID"]
    return MODELS[-1]["Model_ID"]  # fallback

# ============================================
# GENERATE MODELS CSV
# ============================================
def generate_models():
    with open('models.csv', 'w', newline='') as f:
        writer = csv.writer(f)
        writer.writerow(['Model_ID', 'Version_Number', 'Algorithm_Type', 'Deployment_Date', 'Status'])
        for m in MODELS:
            writer.writerow([m["Model_ID"], m["Version_Number"], m["Algorithm_Type"], m["Deployment_Date"], m["Status"]])
    print(f"models.csv generated: {len(MODELS)} models")

# ============================================
# GENERATE SENSORS
# ============================================
def generate_sensors():
    sensors = []
    with open('sensors.csv', 'w', newline='') as f:
        writer = csv.writer(f)
        writer.writerow(['Sensor_ID', 'District', 'Intersection_Type', 'Status'])
        for i in range(1, NUM_SENSORS + 1):
            sensor_id = f"SENS-{i:03d}"
            district = random.choice(districts)
            intersection = random.choice(intersection_types)
            sensors.append({'id': sensor_id, 'district': district, 'intersection': intersection})
            writer.writerow([sensor_id, district, intersection, "Active"])
    print(f"sensors.csv generated: {NUM_SENSORS} sensors")
    return sensors

# ============================================
# GENERATE TRAFFIC LOGS + PREDICTION LOGS
# ============================================
def generate_logs(sensors):
    traffic_rows = 0
    prediction_rows = 0

    with open('traffic_logs.csv', 'w', newline='') as f_traffic, \
         open('prediction_logs.csv', 'w', newline='') as f_pred:

        traffic_writer = csv.writer(f_traffic)
        traffic_writer.writerow([
            'Timestamp', 'Sensor_ID', 'Total_Traffic_Volume',
            'Average_Vehicle_Speed', 'Max_Vehicle_Speed', 'Missing_Sensor_Readings'
        ])

        pred_writer = csv.writer(f_pred)
        pred_writer.writerow([
            'Timestamp', 'Sensor_ID', 'Model_ID', 'Total_Predictions',
            'True_Positives', 'False_Positives', 'False_Negatives'
        ])

        current_date = START_DATE

        while current_date < END_DATE:
            hour = current_date.hour
            is_peak = hour in [7, 8, 9, 17, 18, 19]
            is_weekend = current_date.weekday() >= 5
            model_id = get_model_for_date(current_date)

            for sensor in sensors:
                sensor_id = sensor['id']

                # ---- TRAFFIC LOG ----
                if is_peak and not is_weekend:
                    base_volume = random.randint(800, 1500)
                    avg_speed = random.uniform(10.0, 25.0)
                elif is_weekend:
                    base_volume = random.randint(100, 600)
                    avg_speed = random.uniform(30.0, 55.0)
                else:
                    base_volume = random.randint(50, 400)
                    avg_speed = random.uniform(35.0, 65.0)

                max_speed = avg_speed + random.uniform(10.0, 30.0)
                missing_readings = random.choices([0, 1, 2, 5], weights=[80, 10, 5, 5])[0]

                traffic_writer.writerow([
                    current_date.strftime("%Y-%m-%d %H:%M:%S"),
                    sensor_id,
                    base_volume,
                    round(avg_speed, 2),
                    round(max_speed, 2),
                    missing_readings
                ])
                traffic_rows += 1

                # ---- PREDICTION LOG ----
                total_preds = max(1, int(base_volume * random.uniform(0.1, 0.3)))

                # Older models perform worse
                model_penalty = {"TRF-V1.0": 0.10, "TRF-V1.1": 0.05, "TRF-V1.2": 0.02, "TRF-V2.0": 0.0}
                penalty = model_penalty.get(model_id, 0)

                if is_peak and not is_weekend:
                    accuracy_rate = random.uniform(0.60, 0.78) - penalty
                elif is_weekend:
                    accuracy_rate = random.uniform(0.75, 0.90) - penalty
                else:
                    accuracy_rate = random.uniform(0.85, 0.98) - penalty

                accuracy_rate = max(0.3, accuracy_rate)  # floor at 30%

                true_positives = int(total_preds * accuracy_rate)
                remaining = total_preds - true_positives
                false_positives = int(remaining * random.uniform(0.3, 0.7))
                false_negatives = remaining - false_positives

                pred_writer.writerow([
                    current_date.strftime("%Y-%m-%d %H:%M:%S"),
                    sensor_id,
                    model_id,
                    total_preds,
                    true_positives,
                    false_positives,
                    false_negatives
                ])
                prediction_rows += 1

            current_date += timedelta(hours=1)

    print(f"traffic_logs.csv generated: {traffic_rows} rows")
    print(f"prediction_logs.csv generated: {prediction_rows} rows")

# ============================================
# MAIN
# ============================================
if __name__ == "__main__":
    random.seed(42)
    generate_models()
    sensors = generate_sensors()
    generate_logs(sensors)
    print("All CSV files generated successfully!")