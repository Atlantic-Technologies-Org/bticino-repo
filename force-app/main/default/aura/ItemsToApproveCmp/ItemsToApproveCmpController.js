({
    doInit : function(component, event, helper) {
        helper.loadItemsToApproveList(component, event, helper);
           var rowActions = helper.getRowActions.bind(this, component),
                       headerActions = [
                           {
                               label: 'All',
                               checked: true,
                               name:'all'
                           },
                           {
                               label: 'Published',
                               checked: false,
                               name:'show_published'
                           },
                           {
                               label: 'Unpublished',
                               checked: false,
                               name:'show_unpublished'
                           }
                       ],
                       fetchData = {
                           name : 'company.companyName',
                           author: 'name.findName',
                           published : 'address.state',
                           isPublished : {type: 'helpers.randomize', values : [0, 1]},
                           published : {type: 'helpers.randomize', values : ["Published", "Unpublished"]}
                       };

          console.log('ItemsToApproveCmp doInit');
          console.log('lista! ' + JSON.stringify(component.get('v.itaWrapperTrattativeList')));
          component.set('v.columns', [
                                        {   label: 'Correlato a',
                                            fieldName: 'itaId',
                                            type: 'url',
                                            typeAttributes: {label: { fieldName: 'name'},target: '_blank' },
                                            sortable : true
                                        },
                                        {   label: 'Name',
                                            fieldName: 'itaObjectId',
                                            type: 'url',
                                            typeAttributes: {label: { fieldName: 'descrizione'},target: '_blank' },
                                            sortable : true
                                        },
                                        {   label: 'Ragione Sociale',
                                            fieldName: 'rsId',
                                            type: 'url',
                                            typeAttributes: {label: { fieldName: 'ragioneSociale'},target: '_blank' },
                                            sortable : true
                                        },
                                        {   label: 'Tipo Trattativa',
                                            fieldName: 'tipoTrattativa',
                                            type: 'text',
                                            sortable : true
                                        },
                                        {   label: 'Modalità di recupero',
                                            fieldName: 'modalitaRecupero',
                                            type: 'text',
                                            sortable : true
                                        },
                                        {   label: 'Fatturato Target',
                                            fieldName: 'fatturatoTarget',
                                            type: 'currency',
                                            typeAttributes: { currencyCode: 'EUR'},
                                            sortable : true
                                        },
                                        {   label: 'Recupero Stimato',
                                            fieldName: 'recuperoStimato',
                                            type: 'currency',
                                            typeAttributes: { currencyCode: 'EUR'},
                                            sortable : true
                                        },
                                        {   label:  $A.get("$Label.c.ITAC_RecentApprover"),
                                            fieldName: 'createdById',
                                            type: 'url' ,
                                            typeAttributes: {label: { fieldName: 'recentApprover'},target: '_blank' },
                                            sortable : true
                                        },
                                        {   label: $A.get("$Label.c.ITAC_Date") ,
                                            fieldName: 'submittedDate',
                                            type: 'date' ,
                                            typeAttributes: {
                                                            day: 'numeric',
                                                            month: 'short',
                                                            year: 'numeric',
                                                            hour: '2-digit',
                                                            minute: '2-digit',
                                                            hour12: false
                                                            },
                                            sortable : true
                                        },
                                        {   label: 'GG Punto Vendita',
                                            fieldName: 'ggId',
                                            type: 'url',
                                            typeAttributes: {label: { fieldName: 'ggPuntoVendita'}, target: '_blank' },
                                            sortable : true
                                        },
                                         { type: 'action', typeAttributes: { rowActions: rowActions } }

                  ]);

      },
      updateColumnSorting: function(component, event, helper) {
          var fieldName = event.getParam('fieldName');
          var sortDirection = event.getParam('sortDirection');
          // assign the latest attribute with the sorted column fieldName and sorted direction

          helper.sortData(component, fieldName, sortDirection);
      },
     handleRowAction: function (component, event, helper) {
         var action = event.getParam('action');
         var row = event.getParam('row');
         var selectedRowsList4Action = [];
         selectedRowsList4Action.push(row);
         switch (action.name) {
             case 'approve_item':
                  helper.goToApproveItems(component, event, helper, selectedRowsList4Action);
                 break;
             case 'reject_item':
                helper.goToRejectItems(component, event, helper, selectedRowsList4Action);
                 break;
             case 'reassign_item':
                 helper.goToReassignItems(component, event, helper, selectedRowsList4Action);
                 break;

         }
     },

     updateSelectedRows: function (component, event, helper) {
            var selectedRows = event.getParam('selectedRows');
            component.set('v.selectedRowsList', selectedRows);
            console.log(JSON.stringify(selectedRows));
     },

     goAllItem: function (component, event, helper) {
     var urlEvent = $A.get("e.force:navigateToURL");
             urlEvent.setParams({
                 "url": "/lightning/o/ProcessInstanceWorkitem/list?filterName=00B20000003jXnlEAE",
                 "target": "_blank"
             });
             urlEvent.fire();
     },
      goHome: function (component, event, helper) {
      var urlEvent = $A.get("e.force:navigateToURL");
              urlEvent.setParams({
                  "url": ""
              });
              urlEvent.fire();
      },

      handleSelectItemAction: function (component, event, helper) {
         var selectedRowsList4Action = component.get('v.selectedRowsList');
         var selectedMenuItemValue = event.getParam("value");
         if(selectedMenuItemValue=='Approve'){
             helper.goToApproveItems(component, event, helper, selectedRowsList4Action);
         } else if (selectedMenuItemValue=='Reject'){
             helper.goToRejectItems(component, event, helper, selectedRowsList4Action);
         } else if(selectedMenuItemValue=='Reassign'){
             helper.goToReassignItems(component, event, helper, selectedRowsList4Action);
         }

      },
      hideModal: function (component, event, helper) {
        helper.setInverseModal(component, event, helper);
      },
      sendApprovalAction: function (component, event, helper) {
          var clickToSave = component.set('v.clickToSave',true);
          var selectedUser = component.get('v.selectedUser');
          var selectedUser = component.get('v.selectedUser');
          var approvalComment = component.get('v.approvalComment');
          var selectedRows = component.get('v.selectedRowsList4Action');
          var approvalAction =  component.get('v.approvalAction');
          var messageCheck =  '';

           var checkApprovalRequest = true;
           console.log('selectedUser ' + JSON.stringify(selectedUser));
           if(selectedUser==null && approvalAction=='Reassign'){
               checkApprovalRequest = false;
           }

           if(checkApprovalRequest){
               helper.goToRequestedAction(component, event, helper);
           } else {
               messageCheck = 'Seleziona un utente';
               helper.showToast(component, event, helper, 'Attenzione!', messageCheck, 'error');
               component.set('v.clickToSave',false);
           }

          console.log('user ' + JSON.stringify(selectedUser));
          console.log('commento ' + JSON.stringify(approvalComment));
          console.log('item ' + JSON.stringify(selectedRows));

      },
      closeModel: function(component, event, helper) {
          // Set isModalOpen attribute to false
          component.set("v.isModalOpen", false);
          $A.get('e.force:refreshView').fire();
      }

});