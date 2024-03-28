global with sharing class BS_PotenzialeEditAll {
    global class PermissionFieldWr{
        @auraEnabled
        public String nomeCampo{get;set;}
        @auraEnabled
        public Boolean bAccesso{get;set;}
        @auraEnabled
        public Boolean bScrittura{get;set;}
    }
    @auraEnabled
    public static Map<String,String> getColumnsName(){
        Map<String,String> labels = new Map<String,String>();
        labels.put('Numero', Schema.sObjectType.Potenziale__c.fields.Name.Label);
        labels.put('Potenziale', Schema.sObjectType.Potenziale__c.fields.Potenziale__c.Label);
        labels.put('PotenzialeFTC', Schema.sObjectType.Potenziale__c.fields.PotenzialeFTC__c.Label);
        labels.put('PrescrittoRR', Schema.sObjectType.Potenziale__c.fields.PrescrittoRR__c.Label);
        labels.put('BaseNegoziata', Schema.sObjectType.Potenziale__c.fields.BaseNegoziata__c.Label);
        labels.put('Venduto', Schema.sObjectType.Potenziale__c.fields.Venduto__c.Label);
        labels.put('InVendorList', Schema.sObjectType.Potenziale__c.fields.InVendorList__c.Label);
        labels.put('InCapitolato', Schema.sObjectType.Potenziale__c.fields.InCapitolato__c.Label);
        labels.put('Semaforo', Schema.sObjectType.Potenziale__c.fields.Semaforo__c.Label);
        //labels.put('Mercato', Schema.sObjectType.Potenziale__c.fields.Mercato__c.Label);
        labels.put('Famiglia', Schema.sObjectType.Potenziale__c.fields.Famiglia__c.Label);
        labels.put('Stato', Schema.sObjectType.Potenziale__c.fields.Stato__c.Label);
        labels.put('Concorrenti', Schema.sObjectType.Potenziale__c.fields.Concorrenti__c.Label);
        labels.put('DataPrimoOrdine', Schema.sObjectType.Potenziale__c.fields.DataPrimoOrdine__c.Label);
        labels.put('VendutoManuale', Schema.sObjectType.Potenziale__c.fields.Venduto_Manuale__c.Label);
        labels.put('VendutoTotale', Schema.sObjectType.Potenziale__c.fields.Totale_Venduto__c.Label);
        return labels;
    }
    @auraEnabled
    public static Map<String,String> getHelpText(){
        Map<String,String> labels = new Map<String,String>();
        labels.put('Numero', Schema.sObjectType.Potenziale__c.fields.Name.getInlineHelpText());
        labels.put('Potenziale', Schema.sObjectType.Potenziale__c.fields.Potenziale__c.getInlineHelpText());
        labels.put('PotenzialeFTC', Schema.sObjectType.Potenziale__c.fields.PotenzialeFTC__c.getInlineHelpText());
        labels.put('PrescrittoRR', Schema.sObjectType.Potenziale__c.fields.PrescrittoRR__c.getInlineHelpText());
        labels.put('BaseNegoziata', Schema.sObjectType.Potenziale__c.fields.BaseNegoziata__c.getInlineHelpText());
        labels.put('Venduto', Schema.sObjectType.Potenziale__c.fields.Venduto__c.getInlineHelpText());
        labels.put('InVendorList', Schema.sObjectType.Potenziale__c.fields.InVendorList__c.getInlineHelpText());
        labels.put('InCapitolato', Schema.sObjectType.Potenziale__c.fields.InCapitolato__c.getInlineHelpText());
        labels.put('Semaforo', Schema.sObjectType.Potenziale__c.fields.Semaforo__c.getInlineHelpText());
        //labels.put('Mercato', Schema.sObjectType.Potenziale__c.fields.Mercato__c.getInlineHelpText());
        labels.put('Famiglia', Schema.sObjectType.Potenziale__c.fields.Famiglia__c.getInlineHelpText());
        labels.put('Stato', Schema.sObjectType.Potenziale__c.fields.Stato__c.getInlineHelpText());
        labels.put('Concorrenti', Schema.sObjectType.Potenziale__c.fields.Concorrenti__c.getInlineHelpText());
        labels.put('DataPrimoOrdine', Schema.sObjectType.Potenziale__c.fields.DataPrimoOrdine__c.getInlineHelpText());
        labels.put('VendutoManuale', Schema.sObjectType.Potenziale__c.fields.Venduto_Manuale__c.getInlineHelpText());
        labels.put('VendutoTotale', Schema.sObjectType.Potenziale__c.fields.Totale_Venduto__c.getInlineHelpText());
        return labels;
        //String Field_Name=SObject.Field__c..getDescribe().getInlineHelpText();

    }
    @auraEnabled
    public static boolean getWritePermission(String parameterId){
        Id idProfilo = UserInfo.getProfileId();
        Id idUtente = UserInfo.getUserId();
        boolean ret = false;
        Profile prof = [SELECT Id,Name,PermissionsModifyAllData FROM Profile WHERE Id =: idProfilo];
        Set<Id> setGruppi = new Set<Id>();
        Set<Id> setGruppiCheck = new Set<Id>();
        Set<Id> setGruppiForQuery = new Set<Id>();
        list<GroupMember> grMem = [SELECT GroupId FROM GroupMember WHERE UserorGroupId =: idUtente];
        for(GroupMember myGroupMember : grMem ){
            setGruppi.add(myGroupMember.GroupId);
            setGruppiCheck.add(myGroupMember.GroupId);
            setGruppiForQuery.add(myGroupMember.GroupId);
        }

        while(!setGruppiCheck.isEmpty()){
            setGruppiCheck.clear();
            grMem = [SELECT GroupId FROM GroupMember WHERE UserorGroupId IN: setGruppiForQuery];
            setGruppiForQuery.clear();
            for(GroupMember myGroupMember : grMem ){
                setGruppi.add(myGroupMember.GroupId);
                setGruppiCheck.add(myGroupMember.GroupId);
                setGruppiForQuery.add(myGroupMember.GroupId);
            }
        }
        setGruppi.add(idUtente);
        list<Z_Progetto__Share> sharing = [SELECT Id,AccessLevel,UserOrGroupId,ParentId
        FROM Z_Progetto__Share
        WHERE ParentId =:parameterId
        AND AccessLevel IN ('Edit','All')
        AND UserOrGroupId IN: setGruppi];
        if(prof.PermissionsModifyAllData){
            ret = true;
        }
        else{
            ret = !sharing.isEmpty();
        }

        return ret;
    }
    @auraEnabled
    public static Z_Progetto__c getProgetto(String parameterId){
        return  [SELECT Id,Name,Owner.Name,Z_Settore_di_Mercato__c,
                Z_Tipo_Lavoro__c,Z_citta__c,Z_Potenziale_IE__c,OwnerId
        FROM Z_Progetto__c WHERE Id =: parameterId LIMIT 1];
    }
    @auraEnabled
    public static list<Potenziale__c> getPotenziali(String progettoId){
        list<Potenziale__c> ret = new list<Potenziale__c>();
        ret = [SELECT Id,Famiglia__c,Potenziale__c,PotenzialeFTC__c,PrescrittoRR__c,BaseNegoziata__c,
                Venduto__c,InVendorList__c,InCapitolato__c,Stato__c,Concorrenti__c,DataPrimoOrdine__c,Venduto_Manuale__c,Totale_Venduto__c,Semaforo__c
        FROM Potenziale__c WHERE Progetto__c =: progettoId ORDER BY Famiglia__c ASC];
        return ret;
    }
    @auraEnabled
    public static List<PermissionFieldWr> getPermissionField(){
        list<PermissionFieldWr> listTempWr = new list<PermissionFieldWr>();

        list<String> potenzialeField = new list<String>();
        //potenzialeField.add('Mercato__c');
        potenzialeField.add('Famiglia__c');
        potenzialeField.add('Potenziale__c');
        potenzialeField.add('PotenzialeFTC__c');
        potenzialeField.add('PrescrittoRR__c');
        potenzialeField.add('BaseNegoziata__c');
        potenzialeField.add('Venduto__c');
        potenzialeField.add('InVendorList__c');
        potenzialeField.add('InCapitolato__c');
        potenzialeField.add('Stato__c');
        potenzialeField.add('Concorrenti__c');
        potenzialeField.add('DataPrimoOrdine__c');
        potenzialeField.add('Venduto_Manuale__c');
        potenzialeField.add('Totale_Venduto__c');
        Map<String, Schema.SObjectField> potenzialiMap  = Schema.SObjectType.Potenziale__c.fields.getMap();

        for (String field : potenzialeField) {
            PermissionFieldWr tempWr = new PermissionFieldWr();
            tempWr = new PermissionFieldWr();
            tempWr.bAccesso=false;
            tempWr.bScrittura=false;

            if (potenzialiMap.get(field).getDescribe().isAccessible()) {
                tempWr.bAccesso=true;
            }
            if(potenzialiMap.get(field).getDescribe().isUpdateable()){
                tempWr.bScrittura=true;
            }
            if(field == 'Mercato__c'){
                tempWr.nomeCampo='Mercato';
            }
            if(field == 'Famiglia__c'){
                tempWr.nomeCampo='Famiglia';
            }
            if(field == 'Potenziale__c'){
                tempWr.nomeCampo='Potenziale';
            }
            if(field == 'PotenzialeFTC__c'){
                tempWr.nomeCampo='PotenzialeFTC';
            }
            if(field == 'PrescrittoRR__c'){
                tempWr.nomeCampo='PrescrittoRR';
            }
            if(field == 'BaseNegoziata__c'){
                tempWr.nomeCampo='BaseNegoziata';
            }
            if(field == 'Venduto__c'){
                tempWr.nomeCampo='Venduto';
            }
            if(field == 'InVendorList__c'){
                tempWr.nomeCampo='InVendorList';
            }
            if(field == 'InCapitolato__c'){
                tempWr.nomeCampo='InCapitolato';
            }
            if(field == 'Stato__c'){
                tempWr.nomeCampo='Stato';
            }
            if(field == 'Concorrenti__c'){
                tempWr.nomeCampo='Concorrenti';
            }
            if(field == 'DataPrimoOrdine__c'){
                tempWr.nomeCampo='DataPrimoOrdine';
            }
            if(field == 'Venduto_Manuale__c'){
                tempWr.nomeCampo='VendutoManuale';
            }
            if(field == 'Totale_Venduto__c'){
                tempWr.nomeCampo='VendutoTotale';
            }
            listTempWr.add(tempWr);
        }
        return listTempWr;
    }
    @auraEnabled
    public static List<Map<String,String>> getInVendor(){

        Schema.DescribeFieldResult fieldResult = Potenziale__c.InVendorList__c.getDescribe();
        List<Map<String,String>> resultList = new List<Map<String,String>>();
        List<Schema.PicklistEntry> values = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry v : values) {
            Map<String,String> picklistValue = new Map<String,String>();
            picklistValue.put('value',v.getValue());
            picklistValue.put('label',v.getLabel());
            resultList.add(picklistValue);
        }
        return resultList;
    }
    @auraEnabled
    public static List<Map<String,String>> getInCapitolato(){

        Schema.DescribeFieldResult fieldResult = Potenziale__c.InCapitolato__c.getDescribe();
        List<Map<String,String>> resultList = new List<Map<String,String>>();
        List<Schema.PicklistEntry> values = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry v : values) {
            Map<String,String> picklistValue = new Map<String,String>();
            picklistValue.put('value',v.getValue());
            picklistValue.put('label',v.getLabel());
            resultList.add(picklistValue);
        }
        return resultList;
    }
    @auraEnabled
    public static List<Map<String,String>> getStato(){

        Schema.DescribeFieldResult fieldResult = Potenziale__c.Stato__c.getDescribe();
        List<Map<String,String>> resultList = new List<Map<String,String>>();
        List<Schema.PicklistEntry> values = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry v : values) {
            Map<String,String> picklistValue = new Map<String,String>();
            picklistValue.put('value',v.getValue());
            picklistValue.put('label',v.getLabel());
            resultList.add(picklistValue);
        }
        return resultList;
    }
    @auraEnabled
    public static List<Map<String,String>> getConcorrenti(){

        Schema.DescribeFieldResult fieldResult = Potenziale__c.Concorrenti__c.getDescribe();
        List<Map<String,String>> resultList = new List<Map<String,String>>();
        List<Schema.PicklistEntry> values = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry v : values) {
            Map<String,String> picklistValue = new Map<String,String>();
            picklistValue.put('value',v.getValue());
            picklistValue.put('label',v.getLabel());
            resultList.add(picklistValue);
        }
        return resultList;
    }

    @auraEnabled
    public static List<Map<String,String>> getFamiglia(){

        Schema.DescribeFieldResult fieldResult = Potenziale__c.Famiglia__c.getDescribe();
        List<Map<String,String>> resultList = new List<Map<String,String>>();
        List<Schema.PicklistEntry> values = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry v : values) {
            Map<String,String> picklistValue = new Map<String,String>();
            picklistValue.put('value',v.getValue());
            picklistValue.put('label',v.getLabel());
            resultList.add(picklistValue);
        }
        return resultList;
    }
    @auraEnabled
    public static void savePotenziali(String list2UpdateString){
        list<Potenziale__c> list2Update = (List<Potenziale__c>)JSON.deserialize(list2UpdateString,List<Potenziale__c>.class);
        update list2Update;

    }
    @auraEnabled
    public static string saveNewPotenziale(String parameterId, String famiglia){
        list<Potenziale__c> listPot = new list<Potenziale__c>();
        list<Incidenza__mdt> listIncidenze = new list<Incidenza__mdt>();
        if(string.isBlank(famiglia)){
            return Label.BSfamigliaObbligatoria;
        }
        listPot = [SELECT Id FROM Potenziale__c WHERE Progetto__c =: parameterId AND Famiglia__c =:famiglia];
        if(!listPot.isEmpty()){
            return Label.BSpotenzialeEsistente;
        }
        Potenziale__c newPot = new Potenziale__c();
        newPot.Progetto__c = parameterId;
        newPot.Famiglia__c = famiglia;
        insert newPot;
        return '';
    }
    @auraEnabled
    public static Decimal getInitialTotFTC(String parameterId){
        Decimal ret = 0;
        list<Potenziale__c> listPot = [SELECT PotenzialeFTC__c FROM Potenziale__c WHERE Progetto__c =: parameterId];
        for(Potenziale__c myPot:listPot){
            if(myPot.PotenzialeFTC__c != null){
                ret = ret + myPot.PotenzialeFTC__c;
            }
        }
        return ret;
    }
    @auraEnabled
    public static Decimal getInitialTotPrev(String parameterId){
        Decimal ret = 0;

        list<Potenziale__c> listPot = [SELECT PrescrittoRR__c FROM Potenziale__c WHERE Progetto__c =: parameterId];
        for(Potenziale__c myPot:listPot){
            if(myPot.PrescrittoRR__c != null){
                ret = ret + myPot.PrescrittoRR__c;
            }
        }

        return ret;
    }
    @auraEnabled
    public static Decimal getInitialTotBase(String parameterId){

        Decimal ret = 0;

        list<Potenziale__c> listPot = [SELECT BaseNegoziata__c FROM Potenziale__c WHERE Progetto__c =: parameterId];
        for(Potenziale__c myPot:listPot){
            if(myPot.BaseNegoziata__c != null){
                ret = ret + myPot.BaseNegoziata__c;
            }
        }

        return ret;
    }
    @auraEnabled
    public static Decimal getInitialTotVenduto(String parameterId){
        Decimal ret = 0;
        list<Potenziale__c> listPot = [SELECT Venduto__c FROM Potenziale__c WHERE Progetto__c =: parameterId];
        for(Potenziale__c myPot:listPot){
            if(myPot.Venduto__c != null){
                ret = ret + myPot.Venduto__c;
            }
        }
        return ret;
    }
    @auraEnabled
    public static Decimal getInitialTotVendutoManuale(String parameterId){
        Decimal ret = 0;
        list<Potenziale__c> listPot = [SELECT Venduto_Manuale__c FROM Potenziale__c WHERE Progetto__c =: parameterId];
        for(Potenziale__c myPot:listPot){
            if(myPot.Venduto_Manuale__c != null){
                ret = ret + myPot.Venduto_Manuale__c;
            }
        }
        return ret;
    }
    @auraEnabled
    public static Decimal getInitialTotVendutoSum(String parameterId){
        Decimal ret = 0;
        list<Potenziale__c> listPot = [SELECT Totale_Venduto__c FROM Potenziale__c WHERE Progetto__c =: parameterId];
        for(Potenziale__c myPot:listPot){
            if(myPot.Totale_Venduto__c != null){
                ret = ret + myPot.Totale_Venduto__c;
            }
        }
        return ret;
    }
    @auraEnabled
    public static Decimal getInitialTotPres(String parameterId){
        Decimal ret = 0;

        list<Potenziale__c> listPot = [SELECT PrescrittoRR__c,Semaforo__c FROM Potenziale__c WHERE Progetto__c =: parameterId];
        for(Potenziale__c myPot:listPot){
            if(myPot.PrescrittoRR__c != null && myPot.Semaforo__c == '<img src="/img/samples/color_green.gif" alt="No image" style="height:20px; width:20px;" border="0"/>'){
                ret = ret + myPot.PrescrittoRR__c;
            }
        }

        return ret;
    }


}