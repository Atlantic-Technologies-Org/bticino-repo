({
	disableCheck : function(component,event,helper) {
		var bool = false;
        var rtOpty = component.get('v.rtOpty');
        var prev = component.get('v.preventivo');
        bool = rtOpty!= null && rtOpty!=undefined && rtOpty.includes('Cliente') && prev!=null && prev!=undefined && (prev.Sincronizzato__c==true || prev.Sincronizzato__c=='true');
        console.log('testiamo 1' + bool);
        console.log('testiamo rtOpty ' + rtOpty);
        console.log('testiamo prev ' + JSON.stringify(prev));
        component.set('v.disableCheck',bool);
	}
})