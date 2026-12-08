package com.akranta.tpm.service.api;

import java.util.List;

import com.akranta.tpm.model.HttpResponse;
import com.akranta.tpm.utils.CommonMessage;

import net.sf.json.JSONObject;

public class ClitCalendarServiceApi {
    private final Api api;

    public ClitCalendarServiceApi(String jwtToken) {
        this.api = new Api(jwtToken);
    }

    /**
     * Calls the Spring Boot /api/clit/web/schedule/save endpoint, matching the
     * legacy clitCalendar_save.clitcal servlet action.
     *
     * Returns "success" or "error"/"no records updated" to match the legacy
     * stnd.get("result") contract the servlet expects.
     */
    public String save(List<String> actlst, String cellId, String mchineId, String shiftId,
            String createdBy, String status, String observation, String tagClass) throws Exception {

        String apiUrl = "/clit/web/schedule/save";
        String jsonPayload = buildSaveJson(actlst, cellId, mchineId, shiftId, createdBy, status, observation, tagClass);

        CommonMessage.debugMsg("CLIT Calendar Save JSON :: " + jsonPayload);

        HttpResponse res = api.makeAuthRequest(apiUrl, "POST", jsonPayload);

        CommonMessage.debugMsg("Response Status Code: " + res.getStatusCode());

        String jsonResponse = res.getBody();
        CommonMessage.debugMsg("JSON Response: " + jsonResponse);

        return parseResult(jsonResponse);
    }

    /**
     * Build JSON payload matching ClitCalendarSaveDto on the Spring Boot side:
     * { "activity":[...], "cellId":"...", "machineId":"...", "shiftId":"...",
     *   "status":"...", "observation":"...", "tagClass":"...", "createdBy":"..." }
     */
    private String buildSaveJson(List<String> actlst, String cellId, String mchineId, String shiftId,
            String createdBy, String status, String observation, String tagClass) {

        StringBuilder str = new StringBuilder();

        str.append("{");
        str.append("\"activity\":").append(toJsonArray(actlst)).append(",");
        str.append("\"cellId\":\"").append(nullSafe(cellId)).append("\",");
        str.append("\"machineId\":\"").append(nullSafe(mchineId)).append("\",");
        str.append("\"shiftId\":\"").append(nullSafe(shiftId)).append("\",");
        str.append("\"status\":\"").append(nullSafe(status)).append("\",");
        str.append("\"observation\":\"").append(nullSafe(observation)).append("\",");
        str.append("\"tagClass\":\"").append(nullSafe(tagClass)).append("\",");
        str.append("\"createdBy\":\"").append(nullSafe(createdBy)).append("\"");
        str.append("}");

        return str.toString();
    }

    private String toJsonArray(List<String> values) {
        StringBuilder sb = new StringBuilder("[");
        if (values != null) {
            for (int i = 0; i < values.size(); i++) {
                if (i > 0) {
                    sb.append(",");
                }
                sb.append("\"").append(nullSafe(values.get(i))).append("\"");
            }
        }
        sb.append("]");
        return sb.toString();
    }

    /**
     * Parses { "stnd": { "result": "success" } } (or "error"/"no records updated")
     * into the plain result string the legacy servlet expects.
     */
    private String parseResult(String json) {
        try {
            JSONObject jsonObj = JSONObject.fromObject(json);
            if (jsonObj.has("stnd") && !jsonObj.isNullObject()) {
                JSONObject stnd = jsonObj.getJSONObject("stnd");
                if (stnd.has("result")) {
                    return stnd.getString("result");
                }
            }
        } catch (Exception e) {
            CommonMessage.debugMsg("Failed to parse CLIT save response: " + e.getMessage());
        }
        return "error";
    }

    private String nullSafe(String value) {
        return value == null ? "" : value;
    }
    
    
}