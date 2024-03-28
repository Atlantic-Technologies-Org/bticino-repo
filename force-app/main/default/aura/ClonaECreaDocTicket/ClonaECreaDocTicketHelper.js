/**
 * Created by gvitanza on 18/09/2020.
 */

({
    /* fetchPicklist : function(component, event, helper){
        var action = component.get("c.getPickListValuesIntoList");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS"){
                var result = response.getReturnValue();
                var plValues = [];
                for (var i = 0; i < result.length; i++) {
                    plValues.push({
                        label: result[i],
                        value: result[i]
                    });
                }
                component.set("v.tipo", plValues);
            }
        });
        $A.enqueueAction(action);
    }, */
    retrieveRecord : function(component, event, helper){
        
        var action = component.get("c.checkProfile");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS"){
                var result = response.getReturnValue();
                console.log('result ----> ' + result);
                
                if(result){
                    component.set("v.checkProfile",true);
                    var action = component.get("c.getRecord");
                    action.setParams({
                        recordId: component.get("v.recordId")
                    });
                    action.setCallback(this, function(response) {
                        var state = response.getState();
                        if (state === "SUCCESS"){
                            var result = response.getReturnValue();
                            console.log('retrieveRecord ----> ' + result.Documentazione__c);
                            component.set("v.value0", result.Documentazione__c);
                            console.log('value0 ----> ' + component.get("v.value0"));
                            component.set("v.visualizza",true);
                        }
                    });
                    $A.enqueueAction(action);
                }else{
                    component.set("v.checkProfile",false);
                }
                
            }
        });
        $A.enqueueAction(action);
        
        
        
    }
});