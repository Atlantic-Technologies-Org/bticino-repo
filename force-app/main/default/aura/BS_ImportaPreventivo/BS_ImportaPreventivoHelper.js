({
    retrieveOfferta : function(component, event, helper) {
        var helper = this;
        var action = component.get('c.getOfferta');
        var idParameter = component.get('v.recordId');
        action.setParams({offId:idParameter});
        action.setCallback(this, function (result) {
            var state = result.getState();
            if (state === "SUCCESS") {
                component.set("v.sourceOff", result.getReturnValue());
                var sourceOff = component.get("v.sourceOff");
                var statoOff = sourceOff.Z_Stato__c;
                if(sourceOff.Z_Stato__c!='In Lavorazione'){
                    component.set("v.messaggioErrore","Lo stato del preventivo non consente l'utilizzo di questa funzionalità");
                }
            }
            else if (state === "INCOMPLETE") {
                console.log("Operation Incomplete");

            }
                else if (state === "ERROR") {
                    var errors = result.getError();
                }
        });
        $A.enqueueAction(action);
    },
    retrieveTipi : function(component, event, helper) {

        var helper = this;
        var action = component.get('c.getTipoList');

        action.setParams({});

        action.setCallback(this, function (result) {

            var state = result.getState();

            if (state === "SUCCESS") {

				var tipiPicklist = result.getReturnValue();

                /* 23/09/2020:ABorsani: replaced logic into Apex controller
                                        Modifiche a flusso di preventivazione RTA

                var emptyElement = {    'label' : '',
                                        'value' : ''
                                    };

                tipiPicklist.splice(0,0,emptyElement);

                var myList = [];
                for(var ind in tipiPicklist){
                    myList.push(tipiPicklist[ind].value);
                }

                component.set("v.tipoList", myList);*/
                component.set("v.tipoList", tipiPicklist);
                //

            }
            else if (state === "INCOMPLETE") {
                console.log("Operation Incomplete");

            }
            else if (state === "ERROR") {
                var errors = result.getError();
            }
        });
        $A.enqueueAction(action);
    },
    countRighePrev : function(component, event, helper) {
        var helper = this;
        var action = component.get('c.countRighe');
        var importPrevId = component.get('v.prev2ImportId');
        console.log('MIRKO::importPrevId::'+importPrevId);
        action.setParams({importPrevId:importPrevId});
        action.setCallback(this, function (result) {
            var state = result.getState();
            console.log("##MIRKO::bCountRighe1::"+component.get("v.bCountRighe"));
            if (state === "SUCCESS") {
                component.set("v.bCountRighe", result.getReturnValue());
                var bCount = component.get("v.bCountRighe");
                console.log('##MIRKO::bCount::'+bCount);
                if(!bCount){
                    component.set("v.messaggioWarning", "Attendere la chiusura automatica della finestra");
                }
                else{
                    component.set("v.messaggioWarning", "Le righe di preventivo da copiare sono molte ed il processo avverrà in modalità batch");
                }
                var messaggioWarning = component.get("v.messaggioWarning");
                console.log('##MIRKO::messaggioWarning::'+messaggioWarning);
            }
            else if (state === "INCOMPLETE") {
                console.log("Operation Incomplete");
            }
			else if (state === "ERROR") {
                var errors = result.getError();
                console.log("Error Count::"+JSON.stringify(errors));
            }
        });
        $A.enqueueAction(action);
    },
    cercaPrev : function(component, event, helper) {
        var helper = this;
        var action = component.get('c.ricercaPreventivo');
        var codeName = component.get('v.codeName');
        var sTipo = component.get('v.tipoFirst');
        var parameterId = component.get('v.recordId');

        action.setParams({codeName:codeName,sTipo:sTipo,prevId:parameterId});
        action.setCallback(this, function (result) {
            var state = result.getState();
            console.log('MIRKO::state::'+state);
            if (state === "SUCCESS") {
                component.set("v.listPrevWr", result.getReturnValue());
                var listPrevWr = component.get("v.listPrevWr");
                component.set("v.sizePrevWrList",listPrevWr.length);
                console.log('MIRKO::listPrevWr::'+JSON.stringify(listPrevWr));
				// PAGINAZIONE INIZIALE
				var pageSize = component.get("v.pageSize");
				component.set("v.totalRecords", listPrevWr.length);
          		component.set("v.startPage", 0);
          		component.set("v.endPage", pageSize - 1);
				var PagList = [];
				for(var i=0; i<pageSize; i++) {
				  if(component.get("v.listPrevWr").length> i)
				  	PagList.push(result.getReturnValue()[i]);
				}
				component.set('v.paginationList', PagList);
                //PAGINAZIONE INIZIALE FINE



                if(listPrevWr.length<1){
                    component.set("v.messaggioWarning","Non esistono preventivi con i criteri di ricerca inseriti");
                }
            }
            else if (state === "INCOMPLETE") {
                console.log("Operation Incomplete");

            }
            else if (state === "ERROR") {
                var errors = result.getError();
            }
        });
        $A.enqueueAction(action);
    },
    importaPrev : function(component, event, helper) {
        var helper = this;
        var action = component.get('c.import');
        var importPrevId = component.get('v.prev2ImportId');
        var sourcePrevId = component.get('v.recordId');
        var bCount = component.get('v.bCountRighe');


        console.log("importPrevId"+importPrevId);
        console.log("sourcePrevId"+sourcePrevId);
        console.log("bCount"+bCount);

        action.setParams({sourcePrevId:sourcePrevId,importPrevId:importPrevId,bCount:bCount});
        action.setCallback(this, function (result) {
            var state = result.getState();
            console.log('MIRKO::state::'+state);
            if (state === "SUCCESS") {
				helper.showToastSuccess(component, 'Il preventivo è stato importato, per visualizzarne il risultato potrebbe essere necessaria un\'attesa di qualche minuto');
                $A.get('e.force:refreshView').fire();
                $A.get("e.force:closeQuickAction").fire();
            }
            else if (state === "INCOMPLETE") {
                console.log("Operation Incomplete");

            }
			else if (state === "ERROR") {
                var errors = result.getError();
                console.log('##MIRKO::errors::'+JSON.stringify(errors));
			}
        });
        $A.enqueueAction(action);
    },
    verificaListino : function(component, event, helper) {
        var helper = this;
        var action = component.get('c.getOfferta2Import');
        var off2ImportId = component.get('v.prev2ImportId');
        action.setParams({offId:off2ImportId});
        action.setCallback(this, function (result) {
            var state = result.getState();
            if (state === "SUCCESS") {
                console.log("###MIRKO::state verifica Listino::"+state);
                component.set("v.importOff", result.getReturnValue());
                var importOff = component.get("v.importOff");
                if(importOff.Z_Listino_ID__c==null || importOff.Z_Listino_ID__c==''){
                    component.set("v.messaggioErrore","Listino selezionato NON valido");
                }
            }
            else if (state === "INCOMPLETE") {
                console.log("Operation Incomplete");

            }
			else if (state === "ERROR") {
				var errors = result.getError();
                console.log("Operation Error::"+JSON.stringify(errors));
			}
        });
        $A.enqueueAction(action);
    },
    responsiveCSSBS : function(component, event, helper) {
        var responsiveTableBS = document.querySelector('[aria-label="responsiveTableBS"]');
        console.log(responsiveTableBS);
        console.log(JSON.stringify(responsiveTableBS));
        $A.util.addClass(responsiveTableBS, 'slds-table');
        $A.util.addClass(responsiveTableBS, 'slds-table_bordered');
        $A.util.addClass(responsiveTableBS, 'slds-table_fixed-layout');
        $A.util.addClass(responsiveTableBS, 'slds-max-medium-table_stacked-horizontal');
        $A.util.addClass(responsiveTableBS, 'slds-m-vertical_small');
        $A.util.addClass(responsiveTableBS, 'slds-wrap');


        var isMobile = $A.get("$Browser.isPhone");
        console.log('isMobile ' +isMobile);
        if(!isMobile){
            var dynamicTruncates = document.querySelectorAll('[aria-label="dynamicTruncate"]');

            for (var i = 0; i < dynamicTruncates.length; i++) {
                $A.util.addClass(dynamicTruncates[i], 'slds-truncate');
            }
        }
    },
    showToastInfo: function (component, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Info",
            "type": "info",
            "message": message,
            "duration": 15000
        });
        toastEvent.fire();
    },
    showToastSuccess: function (component, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Success",
            "type": "success",
            "message": message,
            "duration": 15000
        });
        toastEvent.fire();
    },
    showToastWarning: function (component, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Warning",
            "type": "warning",
            "message": message,
            "duration": 15000
        });
        toastEvent.fire();
    }
})