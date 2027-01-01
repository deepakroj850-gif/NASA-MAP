# SAR Rescue AI

Full-stack prototype for transparent Sentinel-1 flood/change analysis. The interface labels example observations as demo data. The backend supports provider-backed Sentinel-1 catalog search when configured and actual GeoTIFF change detection when rasters are supplied; it does not claim the bundled demo is a real observation.

## Start on Windows

Run `start-backend.bat` and `start-frontend.bat` in two separate terminals (double-clicking each also works). The first backend launch creates a virtual environment and installs Python packages; the first frontend launch installs npm packages. Open http://localhost:5173 after Vite reports that it is ready. The backend docs are at http://localhost:8000/docs.

If PowerShell blocks `npm.ps1`, these launch scripts already call `npm.cmd` and avoid that policy issue. Backend environment options are in `backend/.env.example`.

To download products after searching the catalogue, copy `backend/.env.example` to `backend/.env` and fill in `COPERNICUS_USERNAME` and `COPERNICUS_PASSWORD` from your Copernicus Data Space account. Restart the backend after editing `.env`. Never put these credentials in frontend files. Downloads are limited by `MAX_DOWNLOAD_GB` (default 2 GB).

Manual startup is also supported: in `backend`, run `.venv\Scripts\python.exe -m uvicorn app.main:app --reload --host 127.0.0.1 --port 8000`; in `frontend`, run `npm.cmd install` once and then `npm.cmd run dev`.

## Load real NASA OPERA water classes

Create a free [NASA Earthdata Login](https://urs.earthdata.nasa.gov/) account and generate a user token in its profile. Authorize PO.DAAC access if NASA prompts you. Copy `backend/.env.example` to `backend/.env`, set `EARTHDATA_TOKEN`, and restart the backend. Tokens expire; NASA currently documents a 60-day lifetime. Keep the token on the backend and never put it in frontend environment variables.

After searching NASA OPERA products, choose **Load water classification** to fetch the protected B01_WTR GeoTIFF, clip it to the selected bounds, and display NASA's water-class pixels and mapped area. The public browse image is only a thumbnail. NASA's WTR water classes used here are open water (1), high-backscatter water (2), and inundated vegetation (7); other mask and no-data classes are excluded. This is a NASA-derived water classification, not a custom AI model or a ground-verified flood boundary.

## Data and scientific limits

Sentinel-1 is an ESA/Copernicus mission. Catalog searches use the Copernicus Data Space OData API and public results can be listed without credentials; product downloads require a Copernicus account. The NASA search queries CMR for OPERA DSWx-S1, a NASA/ASF DAAC Level-3 surface-water classification derived from Sentinel-1; public browse images appear with the returned products and the **Load water classification** action reads the NASA OPERA WTR GeoTIFF, clips it to the selected bounds, and maps actual NASA water classes. This protected raster requires a NASA Earthdata Login user token in `backend/.env` as `EARTHDATA_TOKEN`; the public browse PNG remains a thumbnail only. NASA OPERA WTR classes 1, 2 and 7 (open water, high-backscatter water, and inundated vegetation) are mapped from the source raster; masked/no-data classes are excluded. The app reports mapped water area inside the selected bounds, not a validated flood impact estimate. The map can also display NASA GPM IMERG precipitation-rate imagery from NASA GIBS for the selected date. IMERG is rainfall context at coarse spatial resolution; it is not a flood extent product. Uploaded-raster threshold analysis still requires aligned VV GeoTIFFs and reports **potential change**, not confirmed flooding. The settlement context queries OpenStreetMap/Overpass for named places inside the saved analysis bounding box; it does not determine whether a place intersects candidate pixels or is flooded. Coverage can be incomplete. The app does not generate safe routes or assert that roads or settlements are affected. Inspect all outputs and verify local conditions before response decisions.

## Layout

- `frontend/`: React + Vite responsive dashboard and map
- `backend/`: FastAPI catalog, analysis jobs and GeoTIFF change detection
- `backend/data/`: local development SQLite database and generated outputs

## Deploy the frontend to Netlify

The repository includes `netlify.toml`; connect the repository to Netlify and it will build the Vite app from `frontend/` and publish `frontend/dist`. Set the Netlify environment variable `VITE_API_URL` to the public URL of a separately hosted backend (without a trailing slash). The FastAPI backend, its credentials, and its persistent data are not hosted by this static frontend deploy. Without `VITE_API_URL`, the app uses `http://localhost:8000`, which only works for local development.

