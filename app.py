
from flask import Flask, render_template, request
import subprocess
import os

app = Flask(__name__)

BASE_DIR = os.path.dirname(os.path.abspath(__file__))


@app.route("/")
def home():
    return render_template("index.html")


@app.route("/predict", methods=["POST"])
def predict():
    try:
        # Get values from HTML form
        area = request.form["Area_sqft"]
        bedrooms = request.form["Bedrooms"]
        bathrooms = request.form["Bathrooms"]
        age = request.form["Age_years"]
        parking = request.form["Parking"]

        # Check that all values are numeric
        values = [area, bedrooms, bathrooms, age, parking]
        for value in values:
            if float(value) < 0:
                return "Values cannot be negative."

        # Run R prediction script
        result = subprocess.run(
            [
                "Rscript",
                os.path.join(BASE_DIR, "tree.R"),
                str(float(area)),
                str(float(bedrooms)),
                str(float(bathrooms)),
                str(float(age)),
                str(float(parking))
            ],
            cwd=BASE_DIR,
            capture_output=True,
            text=True,
            check=True
        )

        prediction = result.stdout.strip().splitlines()[-1]

        return render_template(
            "index.html",
            prediction=prediction
        )

    except FileNotFoundError:
        return "Rscript not found. Please install R and add it to PATH."

    except subprocess.CalledProcessError as e:
        return "R Error: " + e.stderr

    except ValueError:
        return "Please enter valid numeric values."

    except Exception as e:
        return "Error: " + str(e)


if __name__ == "__main__":
    app.run(debug=True)
