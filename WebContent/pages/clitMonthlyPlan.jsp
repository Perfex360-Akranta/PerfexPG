<%-- /pages/clitMonthlyPlan.jsp  (forwarded from clitMonthlyPlan_input.clitcal) --%>
<script type="text/javascript">
jQuery.noConflict();

var CLIT_URL = 'clitMonthlyPlan_input.clitcal';
// action that renders the CLIT Schedule page (confirm it is the same action the menu uses for that screen)
var CLIT_SCHEDULE_URL = 'clitCalendar_input.clitcal';

var MONTHS = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];


var CLIT_DONE    = { txt: '', fg: '#000', bg: '#57EB07' };   // completed
var CLIT_PENDING = { txt: '', fg: '#000', bg: '#E1F043' };   // not completed
var CLIT_STATUS = { '1': CLIT_DONE, '4': CLIT_PENDING, '6': CLIT_PENDING, '7': CLIT_PENDING };
var clitSel = { col: -1 };

function clitSelectedMonth() {
	var v = jQuery('#dtMonth').datebox('getValue');           // "Oct-2026"
	return v ? v : jQuery('#hdnInitMonth').val();
}

/* function clitViewGrid() {
	var month = clitSelectedMonth();
	jQuery('#hdnMonth').val(month);
	// same filter form the Monthly Plan page passes to processGridnew
	var filterString = '?q=2&dtFromMonth=' + month + '&dtToMonth=' + month;
	processGridnew(CLIT_URL, filterString, 'CLITgrid', 'CLITpager', '', 'clitDBLClick', '', 'clitGridComplete');
} */
function viewGrid(url,filterString) {
	var month = clitSelectedMonth();
	jQuery('#hdnMonth').val(month);
	// same filter form the Monthly Plan page passes to processGridnew
	filterString = filterString + '&dtFromMonth=' + month + '&dtToMonth=' + month;
	processGridnew(CLIT_URL, filterString, 'CLITgrid', 'CLITpager', '', 'clitDBLClick', '', 'clitGridComplete');
	return true;
}

// called by processGridnew after every load / page change (same "<name>_afterLoad" convention as the monthly plan page)
function clitGridComplete_afterLoad(data) {
	var grid = jQuery('#CLITgrid');
	var cm = grid.jqGrid('getGridParam', 'colModel');
	var dayCols = [];
/* 	for (var i = 0; i < cm.length; i++) {
		if (/^d\d+$/i.test(cm[i].name)) { dayCols.push(i); }
	} */

    for (var i = 0; i < cm.length; i++) {

        // Match d1, d1_s1, d1_s2, d1_s3, etc.
        if (/^d\d+(?:_s\d+)?$/i.test(cm[i].name)) {
            dayCols.push(i);
        }
    }
	// style the cells straight on the DOM (much faster than a setCell per cell)
	grid.find('tr.jqgrow').each(function () {
		for (var k = 0; k < dayCols.length; k++) {
			var td = this.cells[dayCols[k]];
			if (!td) { continue; }
			var v = jQuery.trim(td.getAttribute('data-st') || td.innerHTML);
			var s = CLIT_STATUS[v];
			if (s) {
				td.setAttribute('data-st', v);
				td.innerHTML = s.txt;
				td.style.backgroundColor = s.bg;
				td.style.color = s.fg;
				td.style.fontWeight = 'bold';
				td.style.textAlign = 'center';
			}
		}
	});
	grid.setGridParam({
		onCellSelect: function (id, cellidx, cellvalue) { clitSel.col = cellidx; }
	});
}

// case-insensitive, underscore-insensitive lookup in getRowData result
function clitRowVal(row, key) {
	var want = key.replace(/_/g, '').toLowerCase();
	for (var p in row) {
		if (p.replace(/_/g, '').toLowerCase() === want) { return row[p]; }
	}
	return '';
}

// double click on a row: act only when the clicked column is a day column
function clitDBLClick(id) {
	var grid = jQuery('#CLITgrid');
	var cm = grid.jqGrid('getGridParam', 'colModel');
	if (clitSel.col < 0 || !cm[clitSel.col]) { return; }
	//var m = /^d(\d+)$/i.exec(cm[clitSel.col].name);
	var m =/^d\d+(?:_s\d+)?$/i.test(cm[clitSel.col].name);
	if (!m) { return; }

// 	var tr = document.getElementById(id);
// 	var td = tr ? tr.cells[clitSel.col] : null;
	var tr = grid.find('tr[id="' + id + '"]')[0];      
	var td = tr ? tr.cells[clitSel.col] : null;
	var status = td ? td.getAttribute('data-st') : '';
	if (!status) { return; }                       // empty day: nothing planned

	var day = ('0' + m[1]).slice(-2);
	var planDate = day + '-' + jQuery('#hdnMonth').val();      // e.g. 07-Oct-2026
	var monIdx = jQuery.inArray(jQuery('#hdnMonth').val().split('-')[0], MONTHS) + 1;
	var planDateNum = parseInt(m[1], 10) + '-' + monIdx + '-' + jQuery('#hdnMonth').val().split('-')[1];   // e.g. 7-10-2026 (same format the schedule page sends today)
	var row = grid.jqGrid('getRowData', id);

	jQuery('#hdnMachId').val(clitRowVal(row, 'machine_id'));
	jQuery('#hdnCellId').val(clitRowVal(row, 'cell_id'));
	jQuery('#hdnFctId').val(clitRowVal(row, 'factory_id'));
	jQuery('#hdnSectId').val(clitRowVal(row, 'line_id'));
	jQuery('#hdnPlanDate').val(planDate);
	jQuery('#hdnPlanDateNum').val(planDateNum);
	jQuery('#hdnStatus').val(status);

	clitOpenSchedule();
}

// function clitOpenSchedule() {
// 	// the mp* parameters below are read by the CLIT Schedule JSP
// 	var qs = 'q=2'
// 	       + '&mpCellId=' + encodeURIComponent(jQuery('#hdnCellId').val())
// 	       + '&mpMachineId=' + encodeURIComponent(jQuery('#hdnMachId').val())
// 	       + '&mpDate=' + encodeURIComponent(jQuery('#hdnPlanDateNum').val())
// 	       + '&mpDateText=' + encodeURIComponent(jQuery('#hdnPlanDate').val());
// 	navigateToNextForm(CLIT_SCHEDULE_URL + '?' + qs, 'CLIT Schedule', null, {});
// }
// function clitOpenSchedule() {
// 	var qs = 'q=2'
// 	       + '&cellId='   + encodeURIComponent(jQuery('#hdnCellId').val())
// 	       + '&mchineId=' + encodeURIComponent(jQuery('#hdnMachId').val());
// 	       + '&factId='   + encodeURIComponent(jQuery('#hdnFctId').val());
	       	
// 	console.log('CLIT schedule URL: ' + CLIT_SCHEDULE_URL + '?' + qs);
// 	navigateToNextForm(CLIT_SCHEDULE_URL + '?' + qs, 'CLIT Schedule', null, {});
// }
// 	function clitOpenSchedule() {
// 		var qs = 'q=2'
// 		       + '&cellId='     + encodeURIComponent(jQuery('#hdnCellId').val())
// 		       + '&mchineId='   + encodeURIComponent(jQuery('#hdnMachId').val())
// 		       + '&factId='     + encodeURIComponent(jQuery('#hdnFctId').val())
// 		       + '&mpDate='     + encodeURIComponent(jQuery('#hdnPlanDateNum').val())
// 		       + '&mpDateText=' + encodeURIComponent(jQuery('#hdnPlanDate').val());
// 		console.log('CLIT schedule URL: ' + CLIT_SCHEDULE_URL + '?' + qs);
// 		navigateToNextForm(CLIT_SCHEDULE_URL + '?' + qs, 'CLIT Schedule', null, {});
// 	}
function clitOpenSchedule() {
	var qs = 'q=2'
	       + '&cellId='     + encodeURIComponent(jQuery('#hdnCellId').val())
	       + '&mchineId='   + encodeURIComponent(jQuery('#hdnMachId').val())
	       + '&factId='     + encodeURIComponent(jQuery('#hdnFctId').val())
	       + '&mpDate='     + encodeURIComponent(jQuery('#hdnPlanDateNum').val())
	       + '&mpDateText=' + encodeURIComponent(jQuery('#hdnPlanDate').val());
	console.log('CLIT schedule URL: ' + CLIT_SCHEDULE_URL + '?' + qs);
	navigateToNextForm(CLIT_SCHEDULE_URL + '?' + qs, 'CLIT Schedule', null, {});
}


jQuery(document).ready(function () {
	// easyui date picker that shows / returns "Mon-YYYY" (same look as From Month in the filter)
	jQuery('#dtMonth').datebox({
		formatter: function (d) { return MONTHS[d.getMonth()] + '-' + d.getFullYear(); },
		parser: function (s) {
			var p = (s || '').split('-');
			var m = jQuery.inArray(p[0], MONTHS);
			var y = parseInt(p[1], 10);
			return (m < 0 || isNaN(y)) ? new Date() : new Date(y, m, 1);
		},
		onSelect: function () { viewGrid('','?q=2'); }                // reload the grid when a date is picked
	});
	var initMonth = jQuery('#hdnInitMonth').val();
	if (!initMonth) { initMonth = MONTHS[new Date().getMonth()] + '-' + new Date().getFullYear(); jQuery('#hdnInitMonth').val(initMonth); }
	jQuery('#dtMonth').datebox('setValue', initMonth);

	jQuery('#refBtn').click(viewGrid('','?q=2'));

	viewGrid('','?q=2');
});
</script>

<div class="wrapper" style="width:100%">
	<div style="margin-left:3%" class="monthlyPlan_border">
		<table style="margin-top:2px;">
			<tr>
				<td><span class="mp-activity" style="background-color:#57EB07;"></span></td>
				<td><label style="font-weight:bold;font-size:11px;">Completed</label></td>
				<td>&nbsp;&nbsp;</td>
				<td><span class="mp-activity" style="background-color:#E1F043;"></span></td>
				<td><label style="font-weight:bold;font-size:11px;">Pending</label></td>
				<td>&nbsp;&nbsp;&nbsp;&nbsp;</td>
				<td><label style="font-weight:bold;font-size:11px;">Month</label></td>
				<td><input id="dtMonth" name="dtMonth" style="width:110px;"/></td>
				<td>&nbsp;&nbsp;</td>
				<td><input type="button" id="refBtn" class="easyui-button" value="Refresh Grid"/></td>
			</tr>
		</table>
		<div id="gridDiv" style="padding-right:1%">
			<table id="CLITgrid" style="width:100%"><tr><td/></tr></table>
			<div id="CLITpager"></div>
		</div>
	</div>
</div>

<input type="hidden" id="hdnInitMonth" value="${requestScope.fromMonth}"/>
<input type="hidden" id="hdnfilter"    value="${requestScope.filterString}"/>
<input type="hidden" id="hdnMonth"     value=""/>
<input type="hidden" id="hdnMachId"    value=""/>
<input type="hidden" id="hdnCellId"    value=""/>
<input type="hidden" id="hdnFctId"     value=""/>
<input type="hidden" id="hdnSectId"    value=""/>
<input type="hidden" id="hdnPlanDate"  value=""/>
<input type="hidden" id="hdnPlanDateNum" value=""/>
<input type="hidden" id="hdnStatus"    value=""/>
