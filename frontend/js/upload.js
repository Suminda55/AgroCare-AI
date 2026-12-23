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



const recommendationCard =
    document.getElementById("recommendationCard");

const recommendationUnavailable =
    document.getElementById("recommendationUnavailable");


function clearRecommendation() {

    recommendationCard.hidden = true;
    recommendationUnavailable.hidden = true;
}


function fillRecommendationList(id, items) {

    const list = document.getElementById(id);

    list.replaceChildren();

    if (!Array.isArray(items)) {
        return;
    }

    for (const item of items) {

        if (typeof item !== "string") {
            continue;
        }

        const li = document.createElement("li");

        li.textContent = item;

        list.appendChild(li);
    }
}


function displayRecommendation(data) {

    clearRecommendation();

    const rec = data.recommendation;

    if (!rec || rec.class_name !== data.disease_name) {

        recommendationUnavailable.hidden = false;

        return;
    }

    const healthy = rec.status === "healthy";

    document.getElementById(
        "recommendationDisease"
    ).textContent = `${rec.crop} - ${rec.display_name}`;

    const priority = document.getElementById(
        "recommendationPriority"
    );

    const priorities = {
        routine_monitoring: "Routine monitoring",
        consult_if_suspected: "Confirm suspected condition",
        prompt_expert_review: "Prompt expert review recommended"
    };

    priority.textContent =
        priorities[rec.priority] || "Seek agricultural advice";

    priority.dataset.level =
        rec.priority === "prompt_expert_review"
            ? "urgent"
            : "normal";

    document.getElementById(
        "symptomsHeading"
    ).textContent = healthy
        ? "What this result means"
        : "Common symptoms";

    document.getElementById(
        "managementHeading"
    ).textContent = healthy
        ? "Routine plant care"
        : "Management if diagnosis is confirmed";

    fillRecommendationList(
        "recommendationSymptoms",
        rec.symptoms
    );

    fillRecommendationList(
        "recommendationManagement",
        rec.management
    );

    fillRecommendationList(
        "recommendationPrevention",
        rec.prevention
    );

    const sources = document.getElementById(
        "recommendationSources"
    );

    sources.replaceChildren();

    for (const source of rec.sources || []) {

        try {

            const url = new URL(source.url);

            if (url.protocol !== "https:") {
                continue;
            }

            const li = document.createElement("li");
            const link = document.createElement("a");

            link.href = url.href;
            link.textContent = source.title;
            link.target = "_blank";
            link.rel = "noopener noreferrer";

            li.appendChild(link);
            sources.appendChild(li);

        } catch {
            continue;
        }
    }

    document.getElementById(
        "recommendationDisclaimer"
    ).textContent = rec.disclaimer || "";

    document.getElementById(
        "recommendationChemicalGuidance"
    ).textContent = rec.chemical_guidance || "";

    document.getElementById(
        "recommendationLocalGuidance"
    ).textContent = rec.local_guidance?.text || "";

    recommendationCard.hidden = false;
}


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
    clearRecommendation();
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
    clearRecommendation();

    result.textContent =
        "Analyzing leaf image. Please wait...";

    try {

        const data = await detectPlantDisease(file);

        displayPrediction(data);
        displayRecommendation(data);

        result.textContent = "Analysis completed.";

    } catch (error) {

        result.textContent = `Error: ${error.message}`;

    } finally {

        button.disabled = false;

        input.disabled = false;
    }
});