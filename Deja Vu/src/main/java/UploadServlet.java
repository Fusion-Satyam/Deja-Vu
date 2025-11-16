
//package com.photo;

import java.io.IOException;
import java.io.InputStream;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.Part;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.drew.imaging.ImageMetadataReader;
import com.drew.metadata.Metadata;
import com.drew.metadata.exif.GpsDirectory;
import com.drew.lang.GeoLocation;

@WebServlet("/upload")
@MultipartConfig
public class UploadServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            // Get uploaded file
            Part filePart = request.getPart("photo");
            if (filePart == null || filePart.getSize() == 0) {
                throw new IllegalArgumentException("No file uploaded");
            }

            try (InputStream fileContent = filePart.getInputStream()) {
                // Extract metadata using metadata-extractor
                Metadata metadata = ImageMetadataReader.readMetadata(fileContent);

                double lat = 0.0, lon = 0.0;
                boolean hasLocation = false;

                // Safely get the first GPS directory rather than casting arbitrary directories
                GpsDirectory gpsDir = metadata.getFirstDirectoryOfType(GpsDirectory.class);
                if (gpsDir != null) {
                    GeoLocation geoLocation = gpsDir.getGeoLocation();
                    if (geoLocation != null && !geoLocation.isZero()) {
                        lat = geoLocation.getLatitude();
                        lon = geoLocation.getLongitude();
                        hasLocation = true;
                    }
                }

                // Send results to JSP
                request.setAttribute("hasLocation", hasLocation);
                request.setAttribute("latitude", lat);
                request.setAttribute("longitude", lon);
                request.setAttribute("fileName", filePart.getSubmittedFileName());

                request.getRequestDispatcher("result.jsp").forward(request, response);
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Error processing file: " + e.getMessage());
        }
    }
}