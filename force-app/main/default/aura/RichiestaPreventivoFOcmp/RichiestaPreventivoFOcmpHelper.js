/**
 * Created by dgagliardi on 05/11/2020.
 */

({
    getUrl : function(component,event,helper){
        var action = component.get("c.richiestaPreventivazione");
        action.setParams({
            'oppoId' : component.get("v.recordId"),
        });
        action.setCallback(this,function(a){
            var state = a.getState();
            console.log('state:: ' + state);
            if (state == 'SUCCESS'){
                var wr = a.getReturnValue();
                console.log('getUrl:: ' + JSON.stringify(wr));
                component.set("v.urlString", wr.url);
                component.set("v.errCode", wr.errCode);
                component.set("v.errMessage", wr.errMess);
            }else{
                var errors = a.getError();
                if(errors){
                    console.log(errors[0]);
                }
            }
        });
        $A.enqueueAction(action);
    }
});