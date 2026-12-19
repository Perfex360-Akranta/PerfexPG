<style>
    #frmUserManual {
        -webkit-user-select: none;
        user-select: none;
    }

   #manualViewer {
    pointer-events: auto;
     -webkit-user-select: none;
        user-select: none;
}
</style>

<script type="text/javascript">



jQuery(document).ready(function () {

   

    // Disable right-click
    jQuery(document)
        .off("contextmenu.userManual", "#frmUserManual")
        .on("contextmenu.userManual", "#frmUserManual", function (e) {

            console.log("Right click detected");

            e.preventDefault();
            return false;
        });

    // Disable common keyboard shortcuts
    jQuery(document)
        .off("keydown.userManual", "#frmUserManual")
        .on("keydown.userManual", "#frmUserManual", function (e) {

            if ((e.ctrlKey || e.metaKey) &&
                ["s", "p", "u"].includes(e.key.toLowerCase())) {

                e.preventDefault();
                return false;
            }
        });

   
    jQuery("#cmbManualModule").change(function () {
    	
    	

        var fileName = jQuery(this).val();

        var contextPath = jQuery("#hdnManualContextPath").val();

        var documentUrl =
            contextPath + "/view_usermanual.um?fileName="
            + encodeURIComponent(fileName)
            + "#toolbar=0&navpanes=0";
       

        if (fileName != "") {

            jQuery("#manualViewer")
                .attr("src", documentUrl)
                .show();

        } else {

            jQuery("#manualViewer")
                .attr("src", "about:blank")
                .hide();
        }

    });
    
    jQuery("#frmUserManual").on("contextmenu", function (e) {
        console.log("Right click detected");
        e.preventDefault();
        return false;
    });

});

function frmUserManual_afterLoadCallBack() {
    toggleCommonFilter(false);
}

</script>

<form id="frmUserManual" name="frmUserManual">

    <input type="hidden"
           id="hdnManualContextPath"
           value="${pageContext.request.contextPath}" />

    <div style="padding:10px;">

        <label>Select Module : </label>

        <select id="cmbManualModule"
                style="width:250px;height:28px;">

            <option value="">-- Select Module --</option>
            
            <option value="Abnormality.pdf">
                Abnormality
            </option>

            <option value="Kaizen_Implementation.pdf">
                Kaizen Implementation
            </option>
            
            <option value="Suggestion_Bank.pdf">
                Suggestion Bank
            </option>

            <option value="Why_Analysis_Analysis.pdf">
                Why-Why Analysis
            </option>

            
            <option value="SimplifiedMom.pdf">
                Simplified MOM and Action Plan
            </option>

            <option value="Minutes_of_Meeting_Documentation.pdf">
                Minutes of Meeting
            </option>
            
           <option value="Action_Plan_Documentation.pdf">
               Action Plan
            </option>
            

        </select>

    </div>

    <div style="padding:5px;">

        <iframe id="manualViewer"
                title="User Manual"
                style="width:100%;
                       height:75vh;
                       border:1px solid #b7ceec;
                       display:none;">
        </iframe>

    </div>

</form>