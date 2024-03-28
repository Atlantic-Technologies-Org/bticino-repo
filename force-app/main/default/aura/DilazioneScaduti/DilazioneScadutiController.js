({
    doInit : function(component, event, helper) {
        helper.retrieveMacrocategoria(component);
        helper.retrieveCodici(component);
        helper.retrieveListCodiciScaduto(component);
        component.set('v.columns', [
            {label: 'Codice Esic', fieldName: 'codice', type: 'text'},
            {label: 'Scaduto', fieldName: 'scaduto', type: 'text'},
            {label: 'Scaduto 30 GG', fieldName: 'scaduto30gg', type: 'text'},
            {label: 'Scaduto 30 x 60 GG', fieldName: 'scaduto30x60gg', type: 'text'},
            {label: 'Scaduto 60 x 90 GG', fieldName: 'scaduto60x90gg', type: 'text'},
            {label: 'Scaduto Over 90 GG', fieldName: 'scadutoOver90gg', type: 'text'},
        ]);
    }
})