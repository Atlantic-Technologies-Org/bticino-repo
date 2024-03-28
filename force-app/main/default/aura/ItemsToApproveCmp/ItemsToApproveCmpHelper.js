({  loadItemsToApproveList : function(component, event, helper) {
            var stringError = '';
            var action = component.get("c.loadTrattativeToApproveList");
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var listITAMap = response.getReturnValue();
                    if(listITAMap!=null && Object.keys(listITAMap.Trattative).length>0){
                        var itaWrapperTrattativeList = listITAMap.Trattative;
                        if(itaWrapperTrattativeList!=null && itaWrapperTrattativeList.length>0){
                            console.log('ITA list Trattative ' + JSON.stringify(itaWrapperTrattativeList));
                            component.set('v.itaWrapperTrattativeList',itaWrapperTrattativeList);
                            component.set('v.showSpinner',false);
                        }
                    } else {
                         component.set('v.noItems',true);
                          component.set('v.showSpinner',false);
                    }
                } else if (state === "INCOMPLETE") {
                    stringError = "Errore sconosciuto (INCOMPLETE)";
                    component.set('v.showSpinner',false);
                } else if (state === "ERROR") {

                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            console.log("Error message: " + errors[0].message);
                            stringError = errors[0].message;
                        }
                    } else {
                        console.log("Unknown error");
                        stringError = "Errore sconosciuto";
                    }
                    component.set('v.showSpinner',false);
                    component.set('v.showError',true);
                    component.set('v.errorMessage',stringError);
                }
            });
            $A.enqueueAction(action);
        },
    sortData: function (component, fieldName, sortDirection) {
        var data = component.get("v.itaWrapperTrattativeList");
        var reverse = sortDirection !== 'asc';
        //sorts the rows based on the column header that's clicked
        data.sort(this.sortBy(fieldName, reverse))
        component.set("v.itaWrapperTrattativeList", data);
        component.set("v.sortedBy", fieldName);
        component.set("v.sortedDirection", sortDirection);
    },
    sortBy: function (field, reverse, primer) {
        var key = primer ? function(x) {return primer(x[field])} : function(x) {return x[field]};
        //checks if the two rows should switch places
        reverse = !reverse ? 1 : -1;
        return function (a, b) {
         return a = key(a), b = key(b), reverse * ((a > b) - (b > a));
        }
    },
    getRowActions: function (cmp, row, doneCallback) {
        console.log(row);
        var actions = [];
        if(row.mostraApprova){
            actions.push({
                'label': 'Approva',
                'name': 'approve_item'
                }
            )
        }
        actions.push({
                     'label': 'Rifiuta',
                     'name': 'reject_item'
                    },
                    {'label': 'Riassegna',
                    'name': 'reassign_item'
                    }
        )
        doneCallback(actions);
    },
      goToApproveItems: function(component, event, helper, selectedRowsList4Action) {

          component.set('v.approvalAction','Approve');
          component.set('v.selectedRowsList4Action',selectedRowsList4Action);
          component.set('v.modalTitle','Reassign Approval Request');
          this.setModal(component, event, helper);
         },
         goToRejectItems: function(component, event, helper, selectedRowsList4Action) {
             component.set('v.approvalAction','Reject');
             component.set('v.selectedRowsList4Action',selectedRowsList4Action);
             component.set('v.modalTitle','Reject Approval Request');
            this.setModal(component, event, helper);

          },
          goToReassignItems: function(component, event, helper, selectedRowsList4Action) {
              component.set('v.approvalAction','Reassign');
              component.set('v.selectedRowsList4Action',selectedRowsList4Action);
              component.set('v.modalTitle','Reassign Approval Request');
             this.setModal(component, event, helper);
           },

           setModal: function(component, event, helper){
               this.showModal(component, 'modaldialog', 'slds-fade-in-');
               this.showModal(component,'backdrop','slds-backdrop--');
           },

           setInverseModal: function(component, event, helper){
                          this.hideModal(component, 'modaldialog', 'slds-fade-in-');
                          this.hideModal(component,'backdrop','slds-backdrop--');
                      },

           showModal: function(component, componentId, className){
                   var modal = component.find(componentId);
                   $A.util.removeClass(modal, className + 'hide');
                   $A.util.addClass(modal, className + 'open');
               },
       hideModal: function(component, componentId, className){
               var modal = component.find(componentId);
               $A.util.addClass(modal, className+'hide');
               $A.util.removeClass(modal, className+'open');
               component.set('v.approvalComment','');
                component.set('v.approvalAction','');
                component.set('v.selectedUser',{});

                component.set('v.selectedRowsList4Action',[]);
                component.set('v.modalTitle','');

           },

        showToast : function(component, event, helper, messageTitle, message, type ) {
            var toastEvent = $A.get("e.force:showToast");
			toastEvent.setParams({
				"title": messageTitle,
				"message": message,
				"type" : type
			});
			toastEvent.fire();
	  },

	  goToRequestedAction: function(component, event, helper) {
	      component.set('v.showSpinner',true);
	      var approvalAction = component.get('v.approvalAction');
	      var selectedITAList = component.get('v.selectedRowsList4Action');
	      var approvalComment = component.get('v.approvalComment');
	      var selectedUser = component.get('v.selectedUser');
	      var stringError = '';
          var action = component.get("c.processListITA");

          var stringApprovalAction = '';
           switch (approvalAction) {
               case 'Approve':
                    stringApprovalAction = 'La richiesta di approvazione';
                   break;
               case 'Reject':
                   stringApprovalAction = 'La richiesta di rifiuto';
                   break;
               case 'Reassign':
                   stringApprovalAction = 'La richiesta di riassegnazione';
                   break;

           }


          action.setParams({
                'approvalAction'    : approvalAction,
                'selectedITAList'   : selectedITAList,
                'approvalComment'   : approvalComment,
                'selectedUser'      : selectedUser
            });
          action.setCallback(this, function(response) {
              var state = response.getState();
              if (state === "SUCCESS") {

                   var returnListError = response.getReturnValue();
                   var listError = returnListError.split('##');
                    console.log('listError--'+listError);
                   var returnMessage = listError[2];
                   var trattativeNonAppprovabili = listError[0];
                   var tutteInapprovabili = listError[1];
                   var returnMessageToast = '';
                   if(returnMessage!=''){
                       returnMessageToast = stringApprovalAction + ' non è andata a buon fine. ' + returnMessage;
                        this.showToast(component, event, helper, 'Attenzione! Si è verificato un errore', returnMessageToast, 'error');
                   } else if(trattativeNonAppprovabili != ''){

                       if(tutteInapprovabili== 'true'){
                           returnMessageToast = 'L\'approvazione non è andata a buon fine per le trattative: ' + trattativeNonAppprovabili+ '\n'+$A.get("$Label.c.Impossibile_Approvare_Trattative");
                           this.showToast(component, event, helper, 'Attenzione, le campagne legate alle trattative sono scadute', returnMessageToast, 'error','sticky');
                       }else{
                           returnMessageToast = 'L\'approvazione non è andata a buon fine per le trattative: ' + trattativeNonAppprovabili+ '\n'+$A.get("$Label.c.Impossibile_Approvare_Trattative");
                           this.showToast(component, event, helper, 'Attenzione, non è stato possibile approvare alcune trattative', returnMessageToast, 'warning','sticky');
                       }

                   }else {
                       returnMessageToast = stringApprovalAction + ' è andata a buon fine.';
                        this.showToast(component, event, helper, 'Complimenti!', returnMessageToast, 'success');
                   }

                   $A.get('e.force:refreshView').fire();

              } else if (state === "INCOMPLETE") {
                  stringError = "Errore sconosciuto (INCOMPLETE)";
                   component.set('v.clickToSave',false);
                 component.set('v.showSpinner',false);
                  this.showToast(component, event, helper, 'Errore!', stringError, 'error');
              } else if (state === "ERROR") {
                  component.set('v.clickToSave',false);
                    component.set('v.showSpinner',false);
                  var errors = response.getError();
                  if (errors) {
                      if (errors[0] && errors[0].message) {
                          console.log("Error message: " + errors[0].message);
                          stringError = errors[0].message;
                      }
                  } else {
                      console.log("Unknown error");
                      stringError = "Errore sconosciuto";
                  }

                  this.showToast(component, event, helper, 'Errore!', stringError, 'error');
                  component.set('v.showSpinner',false);
                  component.set('v.showError',true);
                  component.set('v.errorMessage',stringError);
              }
          });
          $A.enqueueAction(action);

	  },
	  showToast : function(component, event, helper, messageTitle, message, type,mode ) {
                  var toastEvent = $A.get("e.force:showToast");
      			toastEvent.setParams({
      			    "mode":mode,
      				"title": messageTitle,
      				"message": message,
      				"type" : type
      			});
      			toastEvent.fire();
      	  },
});