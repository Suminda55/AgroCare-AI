
const SCAN_HISTORY_URL = "/api/scans?limit=50";

const totalScansElement = document.getElementById("totalScans");
const recentScansElement = document.getElementById("recentScans");
const lastScanDateElement = document.getElementById("lastScanDate");
const recentScansBody = document.getElementById("recentScansBody");


function formatScanDate(dateValue, includeTime = false) {

    if (!dateValue) {
        return "--";
    }

    const date = new Date(dateValue);

    if (Number.isNaN(date.getTime())) {
        return "--";
    }

    if (includeTime) {
        return date.toLocaleString("en-LK", {
            year: "numeric",
            month: "short",
            day: "2-digit",
            hour: "2-digit",
            minute: "2-digit"
        });
    }

    return date.toLocaleDateString("en-LK", {
        year: "numeric",
        month: "short",
        day: "2-digit"
    });
}


function showTableMessage(message) {

    recentScansBody.replaceChildren();

    const row = document.createElement("tr");
    const cell = document.createElement("td");

    cell.colSpan = 5;
    cell.className = "empty-state";
    cell.textContent = message;

    row.appendChild(cell);
    recentScansBody.appendChild(row);
}


function createTextCell(value) {

    const cell = document.createElement("td");

    cell.textContent = value;

    return cell;
}


function createScanRow(scan) {

    const row = document.createElement("tr");

    // Scan ID
    row.appendChild(
        createTextCell(`#${scan.scan_id}`)
    );

    // Scan Date
    row.appendChild(
        createTextCell(
            formatScanDate(scan.scan_date, true)
        )
    );

    // Disease Name
    row.appendChild(
        createTextCell(
            scan.disease_name || "Not analyzed yet"
        )
    );

    // Confidence
    let confidenceText = "--";

    if (scan.confidence !== null && scan.confidence !== undefined) {

        const confidence = Number(scan.confidence);

        if (Number.isFinite(confidence)) {
            confidenceText = `${confidence}%`;
        }
    }

    row.appendChild(
        createTextCell(confidenceText)
    );

    // Uploaded Image
    const imageCell = document.createElement("td");

    const image = document.createElement("img");

    image.src = `/api/scans/${encodeURIComponent(scan.scan_id)}/image`;
    image.alt = `Plant image for scan ${scan.scan_id}`;
    image.loading = "lazy";
    image.width = 72;
    image.height = 56;

    image.style.objectFit = "cover";
    image.style.borderRadius = "6px";
    image.style.display = "block";

    image.onerror = function () {

        const unavailable = document.createElement("span");

        unavailable.textContent = "Unavailable";

        image.replaceWith(unavailable);
    };

    imageCell.appendChild(image);

    row.appendChild(imageCell);

    return row;
}


function displayScanHistory(data) {

    const scans = Array.isArray(data.scans)
        ? data.scans
        : [];

    // Total Scans
    const totalCount = Number(data.total_count);

    totalScansElement.textContent =
        Number.isFinite(totalCount)
            ? totalCount
            : scans.length;

    // Recent Scans
    recentScansElement.textContent = scans.length;

    // Latest Scan Date
    if (scans.length > 0) {

        lastScanDateElement.textContent =
            formatScanDate(scans[0].scan_date);

    } else {

        lastScanDateElement.textContent = "--";
    }

    // Display Scan Table
    recentScansBody.replaceChildren();

    if (scans.length === 0) {

        showTableMessage("No scans found. Upload your first plant image.");

        return;
    }

    scans.forEach(function (scan) {

        const row = createScanRow(scan);

        recentScansBody.appendChild(row);
    });
}


async function loadDashboard() {

    try {

        const response = await fetch(
            SCAN_HISTORY_URL,
            {
                method: "GET",
                headers: {
                    "Accept": "application/json"
                },
                credentials: "same-origin"
            }
        );

        const data = await response.json().catch(() => ({}));

        if (!response.ok) {

            if (response.status === 401 || response.status === 403) {
                throw new Error("Please log in to view your dashboard.");
            }

            throw new Error(
                data.message || "Unable to load scan history."
            );
        }

        if (data.success !== true) {

            throw new Error(
                data.message || "Failed to load dashboard data."
            );
        }

        displayScanHistory(data);

    } catch (error) {

        console.error("Dashboard Error:", error);

        totalScansElement.textContent = "--";
        recentScansElement.textContent = "--";
        lastScanDateElement.textContent = "--";

        showTableMessage(error.message);
    }
}


// Load Dashboard Data
loadDashboard();
