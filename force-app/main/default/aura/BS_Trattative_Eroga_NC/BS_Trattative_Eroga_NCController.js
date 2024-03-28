({
    doInit : function(component, event, helper)
	{
		console.log('v.recordId: '+component.get('v.recordId'));
		console.log('RecordName: '+component.get('v.sObjectName'));
		
		helper.doInitCall(component);
	}
})