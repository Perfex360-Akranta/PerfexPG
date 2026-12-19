package com.akranta.tpm.controller;

import java.io.IOException;
import java.io.InputStream;

import org.apache.commons.io.IOUtils;

import com.akranta.tpm.utils.CommonMessage;

import jakarta.servlet.ServletException;
import jakarta.servlet.ServletOutputStream;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.net.URL;
import java.net.URLConnection;
import java.io.EOFException;

public class UserManualServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private static final String USER_MANUAL_PATH = "/WEB-INF/Usermanuals/";
    
    private static final String USER_VIDEO_PATH =
            "/WEB-INF/UserVideos/";

    @Override
    public void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws IOException, ServletException {

        process(request, response);
    }

    @Override
    public void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws IOException, ServletException {

        process(request, response);
    }

    private void process(
            HttpServletRequest request,
            HttpServletResponse response)
            throws IOException, ServletException {

        String action = UIUtils.getActionPart(request);

        CommonMessage.debugMsg("User Manual Action: " + action);

        if ("view_usermanual.um".equals(action)) {

            viewUserManual(request, response);

        }
        else if(action.equals("userManualInput.um"))
		{
			UIUtils.forwardRequest(request, response,"/pages/UserManuals.jsp");
		}
        
        else if ("userVideoInput.um".equals(action)) {

            UIUtils.forwardRequest(
                    request,
                    response,
                    "/pages/VideoViewer.jsp");

        } else if ("view_uservideo.um".equals(action)) {

            viewUserVideo(request, response);

        }
        
        else {

            response.sendError(HttpServletResponse.SC_NOT_FOUND);

        }
    }

    private void viewUserManual(
            HttpServletRequest request,
            HttpServletResponse response) throws IOException {

        // Validate logged-in user
        if (request.getSession(false) == null
                || UIUtils.getLoginUser(request) == null) {

            response.sendError(
                    HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        String fileName = request.getParameter("fileName");

        // Validate PDF filename
        if (fileName == null
                || !fileName.matches("[a-zA-Z0-9_-]+\\.pdf")) {

            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        String filePath = USER_MANUAL_PATH + fileName;

        CommonMessage.debugMsg("User Manual Path: " + filePath);

        try (InputStream input =
                getServletContext().getResourceAsStream(filePath)) {

            if (input == null) {

                response.sendError(
                        HttpServletResponse.SC_NOT_FOUND);
                return;
            }

            response.setContentType("application/pdf");

            response.setHeader(
                    "X-Frame-Options", "SAMEORIGIN");

            response.setHeader(
                    "Content-Disposition",
                    "inline; filename=\"" + fileName + "\"");

            response.setHeader(
                    "X-Content-Type-Options", "nosniff");

            ServletOutputStream output =
                    response.getOutputStream();

            IOUtils.copy(input, output);

            output.flush();
        }
    }
    
    private void viewUserVideo(
            HttpServletRequest request,
            HttpServletResponse response) throws IOException {

        // 1. Validate logged-in user
        if (request.getSession(false) == null
                || UIUtils.getLoginUser(request) == null) {

            response.sendError(
                    HttpServletResponse.SC_UNAUTHORIZED);

            return;
        }

        // 2. Validate filename
        String fileName = request.getParameter("fileName");

        if (fileName == null
                || !fileName.matches("[a-zA-Z0-9_-]+\\.mp4")) {

            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST);

            return;
        }

        // 3. Resolve private video resource
        String filePath = USER_VIDEO_PATH + fileName;

        URL resource = getServletContext().getResource(filePath);

        if (resource == null) {

            response.sendError(
                    HttpServletResponse.SC_NOT_FOUND);

            return;
        }

        URLConnection connection = resource.openConnection();

        connection.setUseCaches(false);

        long fileLength = connection.getContentLengthLong();

        if (fileLength <= 0) {

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR);

            return;
        }

        // 4. Configure response headers
        response.setContentType("video/mp4");

        response.setHeader("Accept-Ranges", "bytes");

        response.setHeader(
                "Content-Disposition",
                "inline; filename=\"" + fileName + "\"");

        response.setHeader(
                "Cache-Control",
                "private, no-store, no-cache, must-revalidate");

        response.setHeader("Pragma", "no-cache");

        response.setHeader("X-Content-Type-Options", "nosniff");

        response.setHeader("X-Frame-Options", "SAMEORIGIN");

        // 5. Handle HTTP Range requests
        long start = 0;
        long end = fileLength - 1;

        String range = request.getHeader("Range");

        boolean partialContent = false;

        if (range != null) {

            try {

                if (!range.matches("bytes=(\\d+-\\d*|-\\d+)")) {
                    throw new IllegalArgumentException();
                }

                String[] ranges =
                        range.substring(6).split("-", -1);

                if (ranges[0].isEmpty()) {

                    long suffixLength = Long.parseLong(ranges[1]);

                    if (suffixLength <= 0) {
                        throw new IllegalArgumentException();
                    }

                    start = Math.max(0, fileLength - suffixLength);

                } else {

                    start = Long.parseLong(ranges[0]);

                    if (!ranges[1].isEmpty()) {

                        end = Math.min(
                                Long.parseLong(ranges[1]),
                                fileLength - 1);
                    }
                }

                if (start >= fileLength || start > end) {
                    throw new IllegalArgumentException();
                }

                partialContent = true;

            } catch (IllegalArgumentException e) {

                response.setHeader(
                        "Content-Range",
                        "bytes */" + fileLength);

                response.setStatus(
                        HttpServletResponse
                                .SC_REQUESTED_RANGE_NOT_SATISFIABLE);

                return;
            }
        }

        long contentLength = end - start + 1;

        if (partialContent) {

            response.setStatus(
                    HttpServletResponse.SC_PARTIAL_CONTENT);

            response.setHeader(
                    "Content-Range",
                    "bytes " + start + "-" + end + "/" + fileLength);
        }

        response.setContentLengthLong(contentLength);

        if ("HEAD".equalsIgnoreCase(request.getMethod())) {
            return;
        }

        // 6. Stream only the requested video bytes
        try (InputStream input = connection.getInputStream()) {

            IOUtils.skipFully(input, start);

            ServletOutputStream output =
                    response.getOutputStream();

            byte[] buffer = new byte[64 * 1024];

            long remaining = contentLength;

            while (remaining > 0) {

                int bytesRead = input.read(
                        buffer,
                        0,
                        (int) Math.min(buffer.length, remaining));

                if (bytesRead == -1) {
                    throw new EOFException("Unexpected end of video");
                }

                output.write(buffer, 0, bytesRead);

                remaining -= bytesRead;
            }

            output.flush();
        }
    }
}