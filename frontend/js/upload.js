const input = document.getElementById("plantImage");
const preview = document.getElementById("preview");
const button = document.getElementById("detectButton");
const result = document.getElementById("result");

const predictionCard =
    document.getElementById("predictionCard");

const predictedDisease =
    document.getElementById("predictedDisease");

const predictedCrop =
    document.getElementById("predictedCrop");

const confidenceValue =
    document.getElementById("confidenceValue");

const confidenceBar =
    document.getElementById("confidenceBar");

const topPredictions =
    document.getElementById("topPredictions");

const MAX_FILE_SIZE = 10 * 1024 * 1024;

let imageURL = null;


function displayPrediction(data) {

    const confidence = Number(data.confidence);

    if (
        !Number.isFinite(confidence) ||
        confidence < 0 ||
        confidence > 100 ||
        !Array.isArray(data.top_predictions)
    ) {
        throw new Error("Invalid prediction response.");
    }

    predictedDisease.textContent = data.disease;

    predictedCrop.textContent = `Crop: ${data.crop}`;

    confidenceValue.textContent =
        `${confidence.toFixed(2)}%`;

    confidenceBar.value = confidence;

    topPredictions.replaceChildren();

    data.top_predictions.slice(0, 3).forEach((item) => {

        const row = document.createElement("li");

        const name = document.createElement("span");

        const score = document.createElement("strong");

        name.textContent =
            `${item.crop} - ${item.disease}`;

        score.textContent =
            `${Number(item.confidence).toFixed(2)}%`;

        row.append(name, score);

        topPredictions.appendChild(row);
    });

    predictionCard.hidden = false;
}


input.addEventListener("change", function () {

    const file = input.files[0];

    if (imageURL) {

        URL.revokeObjectURL(imageURL);

        imageURL = null;
    }

    preview.hidden = true;
    predictionCard.hidden = true;
    result.textContent = "";

    if (!file) {
        return;
    }

    if (
        !["image/jpeg", "image/png"].includes(file.type)
    ) {

        result.textContent =
            "Please select a JPEG or PNG image.";

        return;
    }

    if (file.size > MAX_FILE_SIZE) {

        result.textContent =
            "Image exceeds the 10 MB limit.";

        return;
    }

    imageURL = URL.createObjectURL(file);

    preview.src = imageURL;

    preview.hidden = false;
});


button.addEventListener("click", async function () {

    const file = input.files[0];

    if (!file || !imageURL) {

        result.textContent =
            "Please upload an image first.";

        return;
    }

    button.disabled = true;

    input.disabled = true;

    predictionCard.hidden = true;

    result.textContent =
        "Analyzing leaf image. Please wait...";

    try {

        const data = await detectPlantDisease(file);

        displayPrediction(data);

        result.textContent = "Analysis completed.";

    } catch (error) {

        result.textContent = `Error: ${error.message}`;

    } finally {

        button.disabled = false;

        input.disabled = false;
    }
});