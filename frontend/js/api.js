const API_URL = "";


async function detectPlantDisease(file) {

    const formData = new FormData();

    formData.append("image", file);

    const response = await fetch(
        API_URL + "/api/detect",
        {
            method: "POST",
            body: formData
        }
    );

    const data = await response.json();

    if (!response.ok) {

        throw new Error(data.message);

    }

    return data;
}