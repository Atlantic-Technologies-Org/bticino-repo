({
    initialBack : function (component, event, helper) {
        //WITH CONSOLE
        var workspaceAPI = component.find("blockWork");
        workspaceAPI.getFocusedTabInfo().then(function(response) {
            var focusedTabId = response.tabId;
            workspaceAPI.closeTab({tabId: focusedTabId});
        });

        //WITHOUT CONSOLE
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({"url": '/500/o'});
        urlEvent.fire();


    }
});