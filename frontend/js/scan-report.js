
"use strict";

const statusElement =
    document.getElementById("reportStatus");

const content =
    document.getElementById("reportContent");

const recommendationCard =
    document.getElementById("recommendationCard");


function setText(id, value) {

    document.getElementById(id).textContent =
        value ?? "";
}


function fillList(id, entries) {

    const list = document.getElementById(id);

    list.replaceChildren();

    if (!Array.isArray(entries)) {
        return;
    }

    for (const entry of entries) {

        if (typeof entry !== "string") {
            continue;
        }

        const item = document.createElement("li");

        item.textContent = entry;

        list.appendChild(item);
    }
}


function showRecommendations(report) {

    const rec = report.recommendation;

    if (!rec || rec.class_name !== report.class_name) {

        document.getElementById(
            "reportNoGuidance"
        ).hidden = false;

        return;
    }

    const healthy = rec.status === "healthy";

    const priority = document.getElementById(
        "reportPriority"
    );

    const labels = {
        routine_monitoring: "Routine monitoring",
        consult_if_suspected: "Confirm suspected condition",
        prompt_expert_review: "Prompt expert review recommended"
    };

    priority.textContent =
        labels[rec.priority] || "Seek agricultural advice";

    priority.dataset.level =
        rec.priority === "prompt_expert_review"
            ? "urgent"
            : "normal";

    setText(
        "reportSymptomsHeading",
        healthy
            ? "What this result means"
            : "Common symptoms"
    );

    setText(
        "reportManagementHeading",
        healthy
            ? "Routine plant care"
            : "Management if diagnosis is confirmed"
    );

    fillList("reportSymptoms", rec.symptoms);

    fillList("reportManagement", rec.management);

    fillList("reportPrevention", rec.prevention);

    const sources =
        document.getElementById("reportSources");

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

    setText("reportDisclaimer", rec.disclaimer);

    setText(
        "reportChemicalGuidance",
        rec.chemical_guidance
    );

    setText(
        "reportLocalGuidance",
        rec.local_guidance?.text
    );

    recommendationCard.hidden = false;
}


async function loadScanReport() {

    try {

        const id = new URLSearchParams(
            window.location.search
        ).get("id");

        if (
            !id ||
            !/^[1-9][0-9]*$/.test(id) ||
            !Number.isSafeInteger(Number(id))
        ) {

            throw new Error("Invalid scan ID.");
        }

        const response = await fetch(
            `/api/scans/${encodeURIComponent(id)}/report`,
            {
                credentials: "same-origin",
                cache: "no-store",
                headers: {
                    "Accept": "application/json"
                }
            }
        );

        const data = await response.json();

        if (!response.ok || data.success !== true) {

            throw new Error(
                response.status === 401
                    ? "Please log in to access this report."
                    : data.message || "Report unavailable."
            );
        }

        const report = data.report;

        if (
            !report ||
            Number(report.scan_id) !== Number(id) ||
            report.inference_repeated !== false
        ) {

            throw new Error("Invalid scan report.");
        }

        const date = new Date(report.scan_date);

        const formattedDate = (
            report.scan_date &&
            !Number.isNaN(date.getTime())
        )
            ? date.toLocaleString("en-LK")
            : "Date unavailable";

        setText(
            "reportScanMetadata",
            `Scan #${id} | ${formattedDate}`
        );

        setText(
            "reportDisease",
            report.display_name
        );

        const statuses = {
            healthy: "Healthy model prediction",
            disease: "Suspected disease or pest",
            unclassified: "Unclassified scan"
        };

        setText(
            "reportPredictionStatus",
            statuses[report.prediction_status] ||
                "Prediction unavailable"
        );

        const confidence = report.confidence;

        const validConfidence =
            Number.isFinite(confidence) &&
            confidence >= 0 &&
            confidence <= 100;

        setText(
            "reportConfidence",
            validConfidence
                ? `${confidence.toFixed(2)}%`
                : "--"
        );

        const bar = document.getElementById(
            "reportConfidenceBar"
        );

        bar.value = validConfidence
            ? confidence
            : 0;

        bar.hidden = !validConfidence;

        const image = document.getElementById(
            "reportImage"
        );

        image.onerror = function () {

            image.hidden = true;

            document.getElementById(
                "reportImageError"
            ).hidden = false;
        };

        image.src =
            `/api/scans/${encodeURIComponent(id)}/image`;

        showRecommendations(report);

        content.hidden = false;

        statusElement.hidden = true;

    } catch (error) {

        content.hidden = true;

        statusElement.hidden = false;

        statusElement.textContent = error.message;
    }
}


loadScanReport();
