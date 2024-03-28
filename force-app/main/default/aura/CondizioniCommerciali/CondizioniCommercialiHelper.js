/**
 * Created by MRicotta on 18/12/2020.
 */

({
    visualizeComponent : function(component, event, helper){
        console.log('test');
        var action = component.get("c.verifyOpportunity");
        action.setParams({
            "recordId": component.get("v.recordId")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if(state === "SUCCESS") {
                var showCmp = false
                showCmp = response.getReturnValue();
                console.log('test2 '+ showCmp);

                if(showCmp == true){
                    var action2 = component.get("c.getInfoOpty");
                    action2.setParams({"recordId": component.get("v.recordId")});
                    action2.setCallback(this, function(response) {
                        var state = response.getState();
                        if(state === "SUCCESS") {
                            var listWR = JSON.parse(response.getReturnValue());
                            var completeVisualization = false;
                            completeVisualization = component.get('v.completeVisualization');
                            if(listWR == null || listWR == undefined || listWR.length<=0){
                                component.set('v.renderizeCard',false);
                            }else{
                                if(completeVisualization == false){
                                    for(var ind in listWR){
                                        listWR[ind].infoProdotti.sort((a, b) => (a.codeProdotto > b.codeProdotto) ? 1 : -1);
                                        if(listWR[ind].infoProdotti.length>3){
                                            listWR[ind].numProduct = '3+';
                                        }else{
                                            listWR[ind].numProduct = listWR[ind].infoProdotti.length;
                                        }
                                        var index = listWR[ind].infoProdotti.length;
                                        listWR[ind].infoProdotti.splice(3, index);
                                    }
                                }else{
                                    for(var ind in listWR){
                                        listWR[ind].infoProdotti.sort((a, b) => (a.codeProdotto > b.codeProdotto) ? 1 : -1);
                                        if(ind==0){
                                            listWR[ind].isFirst=true;
                                        }else{
                                            listWR[ind].isFirst=false;
                                        }
                                        listWR[ind].numProduct = listWR[ind].infoProdotti.length;
                                    }
                                }

                                component.set('v.renderizeCard',showCmp);
                                component.set('v.listOptyInfo',listWR);
                                this.setTableHeader(component);
                            }
                        }else{
                            var errors = response.getError();
                            if(errors) {
                              console.log('error ' + JSON.stringify(errors));
                            }
                        }
                    });
                    $A.enqueueAction(action2);
                }
            }else{
                var errors = response.getError();
                if(errors) {
                  console.log('error ' + JSON.stringify(errors));
                }
            }
        });
        $A.enqueueAction(action);
    },
    setTableHeader : function(component) {
        var labelsObj = component.get("v.labels");
        var headerColumns = [
            {"label": 'Prodotto', "fieldName": 'idProdotto', "type": 'url', "typeAttributes": { "label": { "fieldName": 'nameProdotto' },"tooltip": { "fieldName": 'nameProdotto' }, "target": '_blank',  },"sortable": false, wrapText: true, },
            {"label": 'Sconto Base', "fieldName": "scontoBase", "type": "percent", "sortable": false, "typeAttributes": { "step": '0.00001', "minimumFractionDigits": '2', "maximumFractionDigits": '3'},"editable": false},
            {"label": 'Sconto Finale', "fieldName": "scontoFinale", "type": "percent", "sortable": false, "typeAttributes": { "step": '0.00001', "minimumFractionDigits": '2', "maximumFractionDigits": '3'},"editable": false},
            {"label": 'Sconto Extra', "fieldName": "scontoExtra", "type": "percent", "sortable": false, "typeAttributes": { "step": '0.00001', "minimumFractionDigits": '2', "maximumFractionDigits": '3'},"editable": false }
        ];
        component.set("v.tableHeader", headerColumns);
    },
});