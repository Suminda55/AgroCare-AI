const API_URL = "";


async function detectPlantDisease(file) {

    const formData = new FormData();

    formData.append("image", file);

    const response = await fetch(
        `${API_URL}/api/detect`,
        {
            method: "POST",
            body: formData,
            credentials: "include"
        }
    );

    const contentType = (
        response.headers.get("content-type") || ""
    );

    if (!contentType.includes("application/json")) {

        throw new Error(
            `Unexpected server response (${response.status})`
        );
    }

    const data = await response.json();

    if (!response.ok || data.success === false) {

        throw new Error(
            data.message || "Disease detection failed"
        );
    }

    return data;
}