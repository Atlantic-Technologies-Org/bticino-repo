@isTest
private class Test_ConsoleMDN {


   /* 31/08/2010:ABorsani: spostato metodo di test dalla classe ConsoleMDN_Prodotti
    * 
    * CONDIZIONI DI COPERTURA
    *
    * - gerarchia prodotti caricata
    */
    public static testmethod void test_ConsoleMDN_Prodotti()
    {   
        PageReference pageRef = Page.consoleMDN_Prodotti1;
        Test.setCurrentPage(pageRef);
        
        consoleMDN_Prodotti that = new consoleMDN_Prodotti();
        
        that.getMacroFam();
        
        Product2 macrofamiglia = [Select p.Id, Z_MDN__c From Product2 p Where p.RecordTypeId=:Cost.RECORD_TYPE_MACROFAMIGLIA LIMIT 1];                 
        ApexPages.currentPage().getParameters().put('idMacrofamiglia', macrofamiglia.Id);
        that.findFamiglie();
        
        Product2 squadra = [Select p.Id, Z_MDN__c From Product2 p Where p.RecordTypeId=:Cost.RECORD_TYPE_SQUADRA LIMIT 1];               
        ApexPages.currentPage().getParameters().put('idFamiglia', squadra.Id);
        that.findGruppi();
        
        Product2 gruppo = [Select p.Id, Z_MDN__c From Product2 p Where p.RecordTypeId=:Cost.RECORD_TYPE_GRUPPO LIMIT 1];                
        ApexPages.currentPage().getParameters().put('idGruppo', gruppo.Id);
        that.findSottogruppi();
        
        Product2 sottogruppo = [Select p.Id, Z_MDN__c From Product2 p Where p.RecordTypeId=:Cost.RECORD_TYPE_SOTTOGRUPPO LIMIT 1];               
        ApexPages.currentPage().getParameters().put('idSottogruppo', sottogruppo.Id);
        that.findArticoli();
        
        that.previusMacrofamiglie();
        that.previusFamiglie();
        that.previusGruppi();
        that.previusSottogruppi();
        
        that.save1();
        that.save2();
        that.save3();
        that.save4();
        that.save5();

        that.cancel();
        
        
        //
        // Modifico una macrofamiglia per testare il trigger di propagazione
        //
        List<String> abilit = new List<String>();
        if(macrofamiglia.Z_MDN__c!=null)
        	abilit = macrofamiglia.Z_MDN__c.split(';');
        	
        if(abilit.size()<1)
        	macrofamiglia.Z_MDN__c = Cost.NEGOZIAZIONE_01+';'+Cost.NEGOZIAZIONE_02;
        else
        	macrofamiglia.Z_MDN__c = Cost.NEGOZIAZIONE_01;
        
        that.macrofamiglie = new List<Product2>();
        that.macrofamiglie.add(new Product2(Id=macrofamiglia.Id,Z_MDN__c=macrofamiglia.Z_MDN__c));
        
        
        VariabiliStatiche.firstRun = true;
        that.save1();
    }
    

   /* 31/08/2010:ABorsani: metodo spostato e corretto dalla classe ConsoleMDN_Profili
    *
    * REQUISITI DI COPERTURA
    * - Esistenta de almeno 2 profili
    */
    public static testmethod void test_ConsoleMDN_Profili()
    {
        consoleMDN_Profili that = new consoleMDN_Profili();
        PageReference pageRef = Page.consoleMDN_Profili;
        Test.setCurrentPage(pageRef);
        
        /*31/08/2010:ABorsani poiché via codice Apex non è possibile eseguire operazioni sui profili,
          e tutti i progili sono stati abilitati alle mdn ho commentato l'istruzione di insert perchè
          crea un record duplicato sul campo di relazione Z_Id_profilo__c*/
        List<Profile> p = [Select p.Id From Profile p limit 2];
        
        Z_Abilitazione_Profili_MDN__c p1 = new Z_Abilitazione_Profili_MDN__c(Z_Id_profilo__c=p.get(0).Id, Z_Nome_profilo__c='aaa');
        Z_Abilitazione_Profili_MDN__c p2 = new Z_Abilitazione_Profili_MDN__c(Z_Id_profilo__c=p.get(1).Id, Z_Nome_profilo__c='bbb');
        
        that.profiliMDN = new List<Z_Abilitazione_Profili_MDN__c>();
        that.profiliMDN.add(p1);
        that.profiliMDN.add(p2);
        
        //insert that.profiliMDN;
        
        that.getMDN();
        that.save();
        that.cancel();  
    }
    
}