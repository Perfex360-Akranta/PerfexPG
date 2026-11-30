
 <!-- <script type="text/javascript" src="js/jquery.easyui.min.js"></script> -->
<%--   <%@ taglib prefix="c" uri="http://java.sun.com/jstl/core_rt" %> --%>


 <script type="text/javascript">	

   jQuery(document).ready(function(){
	  
       initialiseForm('frmPcsShutDown');	    	  
       jQuery('#submitForm').val('frmPcsShutDown'); // set the id of form to submit  txtjhTime
       
 	   formatDateBox('dtebdmsReporteddate','dd-MMM-yyyy');
 	
	  fillWithCurrentDate('spnbdmsProdacceptime');
	//  jQuery('#cmbplosshift').combobox('disable');
	 
	   var flId = jQuery("#hdnFlid").val();
	 
		
		   setFieldValue('dtebdmsReporteddate',jQuery('#hdnbdmslossdate').val());
		   
		   var jhTime= jQuery('#hdnjhTime').val();
		  
		   jQuery('#cmbplosshift').combobox('setValue',jQuery('#hdnShiftid').val());
		   setFieldValue('txtjhTime',jhTime);

		     readOnlyFields("cmbplosshift");
		  	 readOnlyFields("txtjhTime");
			readOnlyFields("dtebdmsReporteddate");
			//readOnlyFields("cmbplosshift");
		    
			var factId="";
				fillComboBox("frmPcsLoss","cmbplosshift","shift.commonFilter?&frmRfilter=yes&factId="+factId);
			
			var factId = jQuery("#frmPcsShutDown input[id='factory']").val();
			   var sectionId = jQuery("#frmPcsShutDown input[id='section']").val();
			   var cellId = jQuery("#frmPcsShutDown input[id='cell']").val();
			   var machId = jQuery("#frmPcsShutDown input[id='machine']").val();
			   var flid = jQuery("#frmPcsShutDown input[id='flid']").val();
			   var dataStr = "&factId="+factId+"&sectionId="+sectionId+"&cellId="+cellId+"&machId="+machId+"&flid="+flId;	  					
			   var cellid = jQuery('#hdnCellId').val();
			  // alert("cell id        "+machId);
			  
				 loadFunctionalLocation("bdmsfunLocation","functionalLoc.brdn","bdmsfunLocationValues","frmPcsShutDown",dataStr);
				 var lossName=jQuery('#hdnlossName').val();
				//  alert(lossName);
			  if(lossName=="shutDown"){
				 // alert(lossName);
				 processGridnew("ShutDownLoss_input.pcs","&cellid="+cellid, "pcsBdGrid", "pcsBdPager","","bdPcsdbl","","loadSuccess");
				 function loadSuccess() {}
					  }
				  else{
					 // alert(lossName);
					 processGridnew("speedLoss_input.pcs","&cellid="+cellid, "pcsBdGrid", "pcsBdPager","","bdPcsdbl","","loadSuccess");
					 
					 jQuery('#lblJhTime').hide();
					 jQuery('#lblNote').hide();
					 jQuery('#txtjhTime').hide();
					 function loadSuccess() {}
			  }	
				//function loadSuccess() {}	
				
   }); 
	   	  
   
  
 /*  jQuery('#btnPcsBdInsert').click(function(){
	  
	   saveForm("frmPcsShutDown","");
	   
   });*/
   jQuery('#btnPcsBdDelete').click(function(){
	    saveForm("frmPcsShutDown","");
	   
   });
   function showAbnormality(id){
	  
		var machineId = jQuery("#pcsBdGrid").jqGrid('getCell',id,1);
		
		//navigateToNextForm('kaizen_input.kaizen?&kznKeyid=&kznStatus=PENDING&mode=modify&closeOn=true&filterButton=false','Kaizen');
		
		var flid = jQuery("#frmPcsShutDownFuntKeyIds input[id='flid']").val();
		var cellId = jQuery("#frmPcsShutDownFuntKeyIds input[id='cell']").val();;
		var date = jQuery('#dtebdmsReporteddate').datebox('getValue');
		
		navigateToNextForm("Abnormality_input.abnForm?machine="+machineId+"&date="+date,"Abnormality Suggestion");
		
	}
   
	function loadSuccess() {
		//alert(1);
   	Numericonly();
	}
   function bdPcsdbl(rowid) {
   } 
/*
   function abnBtn(id, options, rowObject){//onclick="showwkaizen('+options.rowId+')TxtJhResult
	  
		return '<input type="button" id="abnBtn_'+options.rowId+'_'+options.pos+'" name="btnpcsBdGrid_'+options.rowId+'_'+options.pos+'" onClick="showAbnormality('+options.rowId+')"  style="width:80px;  height:23px;"   class="easyui-button" value="Abnormality"/>';
	}
	*/
   function quantityFormatter(cellvalue, options, rowObject) {	
		var rowId = options.rowId;
		var formatStr  = '<input id="LUB_'+rowId+'"' ;
		formatStr  += ' type="text"    value="'+rowObject[5]+'" style="width:80px;text-align:right; " > ';
		return formatStr;
	}
  	 function downTimeGrid(){	

			fillDwnTimeFields();
  	 }
  	function woStartEvt()
	{        		
		dtebdmsWostarttime_onSelect(null);
	}
  	function Numericonly(){
  		 var allRows = jQuery("#sapInfoGrid").jqGrid('getRowData');							
  			for( var i = 1; i <= allRows.length;i++){
  				numericTextBox('LUB_'+i);
  			}
  	 	}
  	function dtebdmsWostarttime_onSelect(date)
  	{
		if(jQuery('#chbbdmsWoendflag').is(':checked') == true)
		{	
    		compareDates('dtebdmsReporteddate','spnbdmsReportedtime','dtebdmsWostarttime','spnbdmsWostart','Start Date should not be lesser than Occurred Date');

    		//TxtJhResult  compareDates('dtebdmsReporteddate','dtebdmsReporteddate','dtebdmsProdaccepdate','','Start Date should not be lesser than Occurred Date');

			actualTimeCalculation();
		}	
	}
  	function TxtJhResult(id, options, rowObject){//alert("");
		var rowId = options.rowId;
		return '<input id="chkIndividual" name="chkIndividual" type="checkbox" value="" />';// onclick="if(this.checked){SapchkboxCheck(\''+rowId + '\');}else{SapchkboxUnCheck(\''+ rowId +'\')}"/>';
	}
 /*  function SapchkboxCheck(rowId){
	  // KEYID -- selected value will be in this column [1 or 0]
	   jQuery("#pcsBdGrid").jqGrid('setCell',rowId,'checkvalue','1');
   }
   function SapchkboxUnCheck(rowId){
	   jQuery("#pcsBdGrid").jqGrid('setCell',rowId,'checkvalue','0');
   } 
   */
/*///////////////////////////
  function getSelecteddata(){
					var allRows = jQuery("#pcsBdGrid").jqGrid('getRowData');
					alert(allRows.length);						
					var jsonArrO ='[';
						for( var i = 0; i <= allRows.length;i++){

							jsonArrO +='{';
						  // var row=jQuery("#sapInfoGrid").jqGrid('getDataIDs');							
						//var col =jQuery("#sapInfoGrid").jqGrid('getGridParam','colModel');  
						var rowData = jQuery("#pcsBdGrid").jqGrid('getRowData',i);
						var keyId = jQuery('#KEYID_'+i).val();//rowData.KeyId; 
							alert(keyId+"  KEYID");
						var clean = jQuery('#CLEAN_'+i).val();//rowData.Qty;
						var lub = jQuery('#LUB_'+i).val();
						var inspect = jQuery('#INSPECT_'+i).val();
						var tighting = jQuery('#TIGHTEN_'+i).val();
						//alert("quantity..."+quantity);
						jsonArrO += '"KEYID" :"'+keyId+'",';
						jsonArrO += '"LUB" :"'+lub+'",';
						jsonArrO += '"INSPECT" :"'+inspect+'",';
						jsonArrO += '"TIGHTEN" :"'+tighting+'",';
						jsonArrO += '"CLEAN" :"'+clean+'"';
						jsonArrO +=   "},";
			
						}
						//jsonArrO = jsonArrO.slice(0,5) + "]"; 
					   // jsonArrO = (jsonArrO!= ']'?jsonArrO:"");
							
							
						return jsonArrO;
				}









   ////////////
   */
   	//	jQuery('#chkIndividual').attr('checked', true);
		//jQuery('#chkIndividual').prop('checked',true);
   		 //  jQuery("#pcsBdGrid").jqGrid('setCell',chkIndividual,'checkvalue','1');
   	
   function TxtJhResult(id, options, rowObject){//alert("");
		var rowId = options.rowId;
		return '<input id="chkIndividual" name="chkIndividual" type="checkbox" value="1" checked   onclick="if(this.checked){SapchkboxCheck(\''+rowId + '\');}else{SapchkboxUnCheck(\''+ rowId +'\')}"/>';
	}
 //  jQuery("#pcsBdGrid").jqGrid('setCell','checkvalue','1');
   
     function SapchkboxCheck(rowId){	 
	   jQuery("#pcsBdGrid").jqGrid('setCell',rowId,'checkvalue','1');
	   alert(1);
   }

   function SapchkboxUnCheck(rowId){
	   jQuery("#pcsBdGrid").jqGrid('setCell',rowId,'checkvalue','0');
   }
  	jQuery('#btnPcsBdInsert').click(function(){	
  	  	alert(1);
		 var colData = JqGridToJsonSelectdRows("pcsBdGrid","checkBox","checkvalue" );/*JqGridToJsonSelectdRows*/
		 alert(2);
		 var JhDetails=colData;
		 alert(colData+"   ........");
			  /*	  		
		var col=jQuery("#pcsBdGrid").jqGrid('getRowData');
			alert(col+"   ........");
		var spareSAPData=getSelecteddata();
		*/
			var ds = "?JhDetails="+JhDetails;
		alert(ds );
		saveForm('frmPcsShutDown',"saveJhLossDetails.pcs"+ds);
	
	});
  	
  	
 	   </script>
 	  
			
<form name="frmPcsShutDown" id="frmPcsShutDown" method="post">

<div>
<div id="wrapper">
	<input id="hdnRecTime" name="hdnRecTime" style="display:none;"/>
	<input id="hdnwsTime" name="hdnwsTime" style="display:none;"/>
	<input id="hdnweTime" name="hdnweTime" style="display:none;"/>
	<input id="hdnProdAccTime" name="hdnProdAccTime" style="display:none;"/>
	<input id="hdnbdanKeyid" name="hdnbdanKeyid" value="${requestScope.bdmTlDtl.bdanKeyid}" style="display:none;"/>
	<input type="hidden" id="hdnRepBDFlag" name="hdnRepBDFlag" value="${requestScope.bdmTlMst.bdmsRepeatedbdflag}">
	<input type="hidden" id="mode" name="mode" value="${requestScope.formMode}">
			<div class="easyui-paddingbfpx" style="position:relative;">
			<div style="margin-top:-21px;padding-left:478px;display:none"><input id="txtbdmsSapNo" type="text" style="width: 150px;"  class="easyui-text" value="${requestScope.bdmTlMst.bdmsKeyid}" disabled/></div>
			<div  style="padding-left: 504px;margin-to: -25px;">
<!--			<img id="" src="images/filemanager1.png"/>-->
<!--			<img id="" src="images/hist3.png"/>-->
			<span id="forNewpp" style="display:none;">
<!--				<img id="" src="images/newpropasal1.png"/>-->
					<input type="button" id="btnNewPP" class="easyui-button" value="New PP Proposal" style="width: 120px;height: 22px;"/>
			</span>			
		   </div>		  
<!--			<div id="forNewPP" style="display:none;padding-left: 800px;"><input type="button" id="btnNewPP" class="easyui-button" value="New PP Proposal" style="width: 120px;height: 25px;"/></div>-->
		   
	    </div>
		<div id="frmPcsShutDownFuntKeyIds">
						<input type="hidden" id="factory" name="cmbbdmsFactoryid" value="${requestScope.bdmTlMst.bdmsFactoryid}"  ></input>
						<input type="hidden" id="section" name="cmbbdmsSectionid" value="${requestScope.bdmTlMst.bdmsSectionid}"  ></input>
						<input type="hidden" id="cell" name="cmbbdmsCellid" value="${requestScope.bdmTlMst.bdmsCellid}" ></input>
						<input type="hidden" id="machine" name="cmbbdmsMachineidhdn" value="${requestScope.bdmTlMst.bdmsMachineid}"></input>
						<input type="hidden" id="flid" name="cmbbdmsFlid" value="${requestScope.bdmTlMst.bdmsFlid}"></input>
						<input type="hidden" id="elementId" name="cmbbdmsElementid" value="${requestScope.bdmTlMst.bdmsElementid}"></input>
		</div>
		<div>
		  <div id="bdmsfunLocation" style="padding-left:10px; width:150px; "></div>	
		
		    </div>
			
		 	</div>
			<!-- 	<input type="button" class="easyui-button"  id="btnEqpLink" value="..." style="height: 22px;"/> -->
				
			</div>			
			 
	   </div>	   
					  
	   	      <div style="padding-left:50px;">
	            	<label class="mandatory-lbl">Date</label>
					<label class="mandatory-lbl" style="padding-left:135px;">Shift</label>
					<label id="lblJhTime" style="padding-left:55px;">JH Time</label>
					
			  </div>
			 
			  <div class="easyui-paddingbfpx">	
				<span style="padding-left: 55px;"><input id="dtebdmsReporteddate"  name="dtebdmsReporteddate" clear="false" class="easyui-datebox" /><!--//value="${requestScope.bdmTlMst.bdmsReporteddate}"  style="width: 85px;" <c:out value = "${requestScope.bdFormBean.disablebdmsReporteddate == true ? ' disabled':''}"/> />
				--></span>
				
				<span style="padding-left:55px;">
				<input  class="easyui-combobox" id="cmbplosshift"  name="cmbplosshift"  disable="disabled" style="width: 50px;"  value="${requestScope.shift}"/>
		   	
				</span>
				<!-- <span style="padding-left: 50px;"><input id="dtebdmsProdaccepdate"  name="dtebdmsProdaccepdate" clear="false" class="easyui-datebox" value="${requestScope.bdmTlMst.bdmsReporteddate}"  style="width: 85px;" <c:out value = "${requestScope.bdFormBean.disablebdmsReporteddate == true ? ' disabled':''}"/> /></span>
				 --><span style="padding-left:30px;"><input type="text"  class="easyui-text" id="txtjhTime" name="txtjhTime"  size="15px;" style="text-align:center;"/></span>
				
				<span id="lblNote" style="padding-left:30px;"><label  style="padding-left:50px; color:Blue;font_weight:bold;">Enter JH TIme in Munutes</label></span>
				
				<span style="Padding-left:200px;">
				<input type="button" id="btnPcsBdInsert" name="btnPcsBdInsert" class="easyui-button" value="Insert" style="display:";/>
				<input type="button" id="btnPcsBdClear" name="btnPcsBdClear" class="easyui-button" value="Clear" style="display:none";/>
				<input type="button" id="btnPcsBdDelete" name="btnPcsBdDelete" class="easyui-button" value="Delete" style="display:none";/>
				</span>
			</div>		
			 
		</div>
		<div style="padding-left:50px;">
 		 
 				<table id='pcsBdGrid'>
    	       		<tr><td></td></tr>
    	       		</table>
				<div id="pcsBdPager"></div>
	
 <input type="hidden" id="hdnbdnkeyID" name="hdnabnkeyID" value="${requestScope.keyid}"/> 
 <input type="hidden" id="hdnFlid" name="hdnFlid" value="${requestScope.flid}"/>
 <input type="hidden" display='none' id="hdnbdmsShiftid" name="hdnbdmsShiftid" value="${requestScope.shiftId}"/>
 <input type="hidden"  display='none' id="hdnCellId" name="hdnCellId" value="${requestScope.cellId}"/>
 <input type="hidden" id="hdncmbbdmsBookedby" name="hdncmbbdmsBookedby" value="${requestScope.empId}"/>
 <input type="hidden" id="hdnbdmsKeyid" name="hdnbdmsKeyid" value="${requestScope.bdmTlmst.bdmsWno}"/>
 <input type="hidden" id="hdnShiftid" name="hdnShiftid" value="${requestScope.shiftId}"/>
 <input type="hidden" id="hdnbdmsTempfield7" name="hdnbdmsbdmsTempfield7" value="${requestScope.availTime}"/>
 <input type="hidden" id="hdnjhTime" name="hdnjhTime" value="${requestScope.jhTime}"/>
 <input type="hidden" id="hdnlossName" name="hdnlossName" value="${requestScope.lossName}"/>
 <input type="hidden" id="hdnbdmslossdate" name="hdnbdmslossdate" value="${requestScope.lossdate}"/>
 <input type="hidden" id="txtbdmsWno" name="txtbdmsWno" value="${requestScope.bdmTlMst.bdmsWno}" class="easyui-text noFocus" tabindex = "-1" disabled style="height: 22px;background-color:#D1E2FD;font-weight:bold;text-align:center;color:#245edc;" <c:out value = "${requestScope.bdFormBean.disablebdmsWno == true ? ' disabled':''}"/>/>
 <input type="hidden" style="display:hide;" id="txtbdmsKeyid" name="cmbbdmsKeyid" value="${requestScope.bdmTlMst.bdmsWno}" tabindex = "-1" disabled style="height: 22px;background-color:#D1E2FD;font-weight:bold;text-align:center;color:#245edc;" <c:out value = "${requestScope.bdFormBean.disablebdmsWno == true ? ' disabled':''}"/>/>
 </div>
 
</form>