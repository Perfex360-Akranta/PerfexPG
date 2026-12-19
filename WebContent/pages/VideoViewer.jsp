<script type="text/javascript">

jQuery(document).ready(function () {

    jQuery("#frmUserVideo").on("contextmenu", function (e) {
        e.preventDefault();
        return false;
    });

    jQuery("#frmUserVideo").on("keydown", function (e) {

        if ((e.ctrlKey || e.metaKey) &&
            ["s", "p", "u"].includes(e.key.toLowerCase())) {

            e.preventDefault();
            return false;
        }
    });

    jQuery("#cmbVideoModule").change(function () {

        var fileName = jQuery(this).val();

        var contextPath =
            jQuery("#hdnVideoContextPath").val();

        var video = document.getElementById("videoViewer");

        video.pause();

        if (fileName !== "") {

            var videoUrl =
                contextPath + "/view_uservideo.um?fileName="
                + encodeURIComponent(fileName);

            video.src = videoUrl;

            jQuery("#videoContainer").show();

            video.load();

        } else {

            video.removeAttribute("src");

            video.load();

            jQuery("#videoContainer").hide();
        }
    });
});

async function toggleVideoPiP() {

    var video = document.getElementById("videoViewer");

    try {

        if (!document.pictureInPictureEnabled) {

            alert("Picture-in-Picture is not supported.");
            return;
        }

        if (document.pictureInPictureElement) {

            await document.exitPictureInPicture();

        } else {

            await video.requestPictureInPicture();
        }

    } catch (error) {

        console.error("PiP Error:", error);
    }
}

function frmUserVideo_afterLoadCallBack() {

    toggleCommonFilter(false);
}

</script>

<form id="frmUserVideo" name="frmUserVideo">

    <input type="hidden"
           id="hdnVideoContextPath"
           value="${pageContext.request.contextPath}" />

    <div style="padding:10px;">

        <label>Select Module : </label>

        <select id="cmbVideoModule"
                style="width:250px;height:28px;">

            <option value="">-- Select Module --</option>

            <option value="Kaizen-Creation.mp4">
                Kaizen Creation
            </option>

            <option value="CBM.mp4">
                Condition Based Maintenance
            </option>

            <option value="Abnormality.mp4">
                Abnormality
            </option>

            <option value="OPL.mp4">
                OPL
            </option>

            <option value="RoleTeam.mp4">
                Role Team Mapping
            </option>

        </select>

    </div>

    <div id="videoContainer"
         style="padding:5px;display:none;">

        <video id="videoViewer"
               controls
               controlsList="nodownload noremoteplayback"
               disableRemotePlayback
               oncontextmenu="return false;"
               preload="metadata"
               style="width:100%;
                      height:70vh;
                      background:black;
                      border:1px solid #b7ceec;">

        </video>

        <div style="padding:10px;text-align:center;">

            <button type="button"
                    onclick="toggleVideoPiP()">

                Picture in Picture

            </button>

        </div>

    </div>

</form>