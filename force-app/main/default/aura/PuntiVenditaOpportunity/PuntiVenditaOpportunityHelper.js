/**
 * Created by Mattia on 16/12/2020.
 */

({
    visualizeComponent : function(component, event, helper){
        console.log('test');
        var action = component.get("c.verifyOpportunity");
        action.setParams({"recordId": component.get("v.recordId")});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if(state === "SUCCESS") {
                var showCmp = false
                showCmp = response.getReturnValue();
                component.set('v.renderizeCard',showCmp);
                console.log('test2 '+ showCmp);

                if(showCmp == true){
                    var action2 = component.get("c.getGG");
                    action2.setParams({"recordId": component.get("v.recordId")});
                    action2.setCallback(this, function(response) {
                        var state = response.getState();
                        if(state === "SUCCESS") {
                            var listWR = JSON.parse(response.getReturnValue());
                            console.log('test2 '+ listWR.length);
                            var completeVisualization = false;
                            completeVisualization = component.get('v.completeVisualization');
                            if(listWR.length>5 && completeVisualization == false){
                                component.set('v.numberOfGG','5+');
                                var index = listWR.length;
                                listWR.splice(5, index);

                            }else{
                                component.set('v.numberOfGG',listWR.length);
                            }

                            component.set('v.listWrGGandTratt',listWR);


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
});