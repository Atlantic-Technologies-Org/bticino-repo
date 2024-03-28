/**
 * Created by Gabriele Vitanza on 20/11/2020.
 */

({
    doInit : function(component, event, helper){
        var action1 = component.get("c.getStatusContratto");
        var action2 = component.get("c.getIdCodiceContratto");
        var action3 = component.get("c.allegaContratto");
        var recId = component.get("v.recordId");
        console.log('##SIMONE0::recId::'+recId);
        action1.setParams({'contrId': component.get("v.recordId")});
        action2.setParams({'contrId': component.get("v.recordId")});


        action1.setCallback(this, function(response){
            var state = response.getState();
            if(state == "SUCCESS"){
                var myContr = response.getReturnValue();
                console.log('##SIMONE1::myContr.Status::'+myContr.Status);
                var ContractStatus = myContr.Status;
                if(ContractStatus != 'Attivato'){
                    component.set("v.error", "Si può stampare il pdf solo se è Attivato.");
                    component.set("v.bError", true);
                }
                else{
                    action2.setCallback(this, function(response){
                        var state = response.getState();
                        if(state == "SUCCESS"){
                            var codiceContratto = response.getReturnValue();
                            console.log('##SIMONE2::codiceContratto::'+codiceContratto);
                            if(codiceContratto == null){
                                component.set("v.error", "Codice contratto non presente in bic.");
                                component.set("v.bError", true);
                            }
                            else{
                                component.set("v.codiceContratto", codiceContratto);
                                console.log('##MIRKO1::codiceContratto::'+codiceContratto);
                                let vfUrl = '/apex/PrintContractPdf?contrId=' + recId + '&codContrattoId=' + codiceContratto
                                console.log('##MIRKO2::vfUrl::'+vfUrl);
                                component.set("v.iframeUrl",vfUrl);
                                //window.open(vfUrl,'_self');
                                console.log('##MIRKO3');
                                action3.setParams({'contrId': component.get("v.recordId"),'codiceId': component.get("v.codiceContratto")});
                                action3.setCallback(this, function(result){
                                    var state = result.getState();
                                    if(state == "SUCCESS"){

                                    }else{
                                        helper.manageCallExceptions(component, event, helper, state, result);
                                    }
                                });
                                $A.enqueueAction(action3);
                            }
                        }else{
                            helper.manageCallExceptions(component, event, helper, state, response);
                        }
                    });
                    $A.enqueueAction(action2);
                }

            }else{
                helper.manageCallExceptions(component, event, helper, state, response);
            }
        });
        $A.enqueueAction(action1);
    }
    /*
    doInit : function(component, event, helper){
        var action = component.get("c.allegaContratto");
        action.setParams({
            'contrId': component.get("v.recordId"),
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state == "SUCCESS"){

            }else{
                helper.manageCallExceptions(component, event, helper, state, response);
            }
        });
        $A.enqueueAction(action);
    }
    */
});