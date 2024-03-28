/**
 * Created by mmarinelli on 13/10/2020.
 */

({
    doInit : function(component, event, helper){
        var recordId = component.get('v.recordId');
        var action = component.get("c.getCase");
        var caso;
        var custSett;
        var ownerId;
        action.setParams({recordId:recordId});
        action.setCallback(this, function(a) {
            var state = a.getState();
            console.log("STATE::"+state);
            if (state === "SUCCESS") {
                console.log("SUCCESS::");
                component.set("v.caso",a.getReturnValue());
                caso = component.get("v.caso");

                var action3 = component.get("c.getUserId");
                action3.setParams({});
                action3.setCallback(this, function(c) {
                    var state3 = c.getState();
                    console.log("STATE::"+state3);
                    if (state3 === "SUCCESS") {
                        console.log("SUCCESS::");
                        component.set("v.currentUserId",c.getReturnValue());
                        ownerId = component.get("v.currentUserId");
                        if(ownerId == caso.OwnerId){
                            component.set("v.bUserOwner",true);
                        }
                        else{
                            component.set("v.bUserOwner",false);
                        }
                        if(component.get("v.bUserOwner")){
                            var action2 = component.get("c.getCustomSetting");
                            action2.setParams({});
                            action2.setCallback(this, function(b) {
                                var state2 = b.getState();
                                console.log("STATE::"+state2);
                                if (state2 === "SUCCESS") {
                                    console.log("SUCCESS::");
                                    component.set("v.custSettCasi",b.getReturnValue());
                                    custSett = component.get("v.custSettCasi");
                                    var tentativiMax = 0;
                                    var tentativiReal = 0;
                                    console.log('###MIRKO::tentativiMax1::'+tentativiMax);
                                    console.log('###MIRKO::tentativiReal1::'+tentativiReal);
                                    console.log('###MIRKO::MaxNumTentativi__c1::'+custSett.MaxNumTentativi__c);
                                    console.log('###MIRKO::Z_NumTentativi__c1::'+caso.Z_NumTentativi__c);
                                    if(custSett.MaxNumTentativi__c!=null){
                                        tentativiMax=custSett.MaxNumTentativi__c;
                                    }
                                    if(caso.Z_NumTentativi__c!=null){
                                        tentativiReal = caso.Z_NumTentativi__c;
                                    }
                                    console.log('###MIRKO::tentativiMax2::'+tentativiMax);
                                    console.log('###MIRKO::tentativiReal2:'+tentativiReal);
                                    if(tentativiReal >= tentativiMax){
                                        component.set("v.bNumMax",true);
                                    }
                                    else{
                                        component.set("v.bNumMax",false);
                                        helper.confermaRep(component); // RIMETTERE NEL CASO NON SI VOGLIA IL TASTO
                                    }

                                }
                                else if (state2 === "ERROR") {
                                    console.log("ERROR::");
                                }
                                else {
                                    console.log("BO");
                                }

                            });
                            $A.enqueueAction(action2);
                        }

                    }
                    else if (state3 === "ERROR") {
                        console.log("ERROR::");
                    }
                    else {
                        console.log("BO");
                    }

                });
                $A.enqueueAction(action3);

            }
            else if (state === "ERROR") {
                console.log("ERROR::");
            }
            else {
                console.log("BO");
            }

        });
        $A.enqueueAction(action);
    },
    conferma : function(component, event, helper){
        helper.confermaRep(component);
    },
    chiudi : function(component, event, helper){
        $A.get('e.force:refreshView').fire();
    }
});