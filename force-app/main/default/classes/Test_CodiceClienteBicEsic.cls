@isTest
private class Test_CodiceClienteBicEsic {

	//Copre metodo CodiceClienteBicEsic.initCodiceCortesia
    static testMethod void initCodiceCortesia() {
       
       	Account acc = [select id
       					from Account
       					limit 1];
       
        Test.startTest();

        List<Z_Codice_Cliente_Bic_Esic__c> listCCBE = new List<Z_Codice_Cliente_Bic_Esic__c>();
        
        for(integer i=0;i<10;i++)
        	 listCCBE.add(TestMethod_Data.createCodiceClienteBicEsic(acc));
        
        //Generazione codice cortesia sequenziale
        insert listCCBE;
        
        integer i=1;
        
        for(Z_Codice_Cliente_Bic_Esic__c ccbe: [select id, Z_CodiceCortesia__c
        										from Z_Codice_Cliente_Bic_Esic__c
        										where id in :listCCBE]){
        	system.assert(ccbe.Z_CodiceCortesia__c==String.valueOf(i), 'Errore assegnazione codice cortesia: atteso '+i+
        												' invece di '+ccbe.Z_CodiceCortesia__c);
        	i++;
        }
        
        //verifica assegnazione codice in aggiornamento, dopo aver forzato il null
        for(Z_Codice_Cliente_Bic_Esic__c ccbe: listCCBE)
        	ccbe.Z_CodiceCortesia__c = null;
        
        update listCCBE;
        
        system.debug('$$$ listCCBE '+listCCBE);
        
        for(Z_Codice_Cliente_Bic_Esic__c ccbe: [select id, Z_CodiceCortesia__c
        										from Z_Codice_Cliente_Bic_Esic__c
        										where id in :listCCBE]){
        	system.assert(ccbe.Z_CodiceCortesia__c==String.valueOf(i), 'Errore assegnazione codice cortesia: atteso '+i+
        												' invece di '+ccbe.Z_CodiceCortesia__c);
        	i++;
        }
        
        //Verifica forzatura valore manuale
        integer k = 100, kOffset = 0;
        for(Z_Codice_Cliente_Bic_Esic__c ccbe: listCCBE){
        	
        	ccbe.Z_CodiceCortesia__c = String.valueOf(k+kOffset);
        	kOffset++;
        }
        update listCCBE;
        
        //Verifica effettiva assegnazione manuale
        kOffset = 0;
        for(Z_Codice_Cliente_Bic_Esic__c ccbe: [select id, Z_CodiceCortesia__c
        										from Z_Codice_Cliente_Bic_Esic__c
        										where id in :listCCBE]){
        	system.assert(ccbe.Z_CodiceCortesia__c==String.valueOf(k+kOffset), 'Errore assegnazione codice cortesia: atteso '+(k+kOffset)+
        												' invece di '+ccbe.Z_CodiceCortesia__c);
        	kOffset++;
        }
        
        Test.stopTest();
    }
    
    //Copre metodo CodiceClienteBicEsic.initCodiceCortesia
    static testMethod void initCodiceCortesia_Dupl() {
    	
		Account acc = [select id
       					from Account
       					limit 1];
       
        Test.startTest();

        List<Z_Codice_Cliente_Bic_Esic__c> listCCBE = new List<Z_Codice_Cliente_Bic_Esic__c>();
        
        for(integer i=0;i<10;i++)
        	 listCCBE.add(TestMethod_Data.createCodiceClienteBicEsic(acc));
        
        //Generazione codice cortesia sequenziale
        insert listCCBE;
    	
    	//Simulazione duplicati
        Z_Codice_Oggetto__c codOggCCBE = [select id, Z_Ultimo_Utilizzato__c
        									from Z_Codice_Oggetto__c
        									where Z_Oggetto__c = :CodiceClienteBicEsic.codOggName];
        //Forzatura valore utilizzato
        decimal startValue = codOggCCBE.Z_Ultimo_Utilizzato__c;
        codOggCCBE.Z_Ultimo_Utilizzato__c = 0;
        update codOggCCBE;
        
        List<Z_Codice_Cliente_Bic_Esic__c> listCCBEDupl = new List<Z_Codice_Cliente_Bic_Esic__c>();
        Z_Codice_Cliente_Bic_Esic__c tmpCcbe;
        
        //Rimozione codice cortesia per copertura eccezione
        for(Z_Codice_Cliente_Bic_Esic__c ccbe: [select id, Z_CodiceCortesia__c
        										from Z_Codice_Cliente_Bic_Esic__c
        										where id in :listCCBE]){
			
			tmpCcbe = TestMethod_Data.createCodiceClienteBicEsic(acc);
			tmpCcbe.Z_CodiceCortesia__c = null;
			
			listCCBEDupl.add(tmpCcbe);
        }
        insert listCCBEDupl;
        
        integer kOffset = listCCBEDupl.size();
        for(Z_Codice_Cliente_Bic_Esic__c ccbe: [select id, Z_CodiceCortesia__c
        										from Z_Codice_Cliente_Bic_Esic__c
        										where id in :listCCBEDupl]){
        	system.assert(ccbe.Z_CodiceCortesia__c==String.valueOf(codOggCCBE.Z_Ultimo_Utilizzato__c+kOffset+1),
        						'Errore assegnazione codice cortesia: atteso '+(codOggCCBE.Z_Ultimo_Utilizzato__c+kOffset+1)+
        												' invece di '+ccbe.Z_CodiceCortesia__c);
        	kOffset++;
        }
        
        //Il contatore sequenzuale si è incrementato automaticamente									
        codOggCCBE = [select id, Z_Ultimo_Utilizzato__c
					from Z_Codice_Oggetto__c
					where Z_Oggetto__c = :CodiceClienteBicEsic.codOggName];
        system.assert(codOggCCBE.Z_Ultimo_Utilizzato__c==startValue+listCCBEDupl.size(), 'Il contatore sequenziale deve valere '+codOggCCBE.Z_Ultimo_Utilizzato__c+
        																				' anziché '+(startValue+listCCBEDupl.size()));
        
        Test.stopTest();
    }
    
    @testSetup
    static void generateData(){
    	
    	//Creo il cap, la nazione e il codice oggetto per l'entità account
	    Z_CAP__c cap = TestMethod_Data.createCAP();
	    insert cap;
	    
	    Z_Nazione__c nazione = TestMethod_data.createNazione();
	    insert nazione;
	    
	    List<Z_Codice_Oggetto__c> listCodOgg = new List<Z_Codice_Oggetto__c>();
	    
	    Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
	    listCodOgg.add(codOgg);
	    
	    //Creazione codice oggetto per codice cliente bic eSic
	    listCodOgg.add(TestMethod_data.createCodiceOggetto(CodiceClienteBicEsic.codOggName, 0));
	    
	    insert listCodOgg;
	    
	    Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
	    insert codServCS;
	    
	    //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;
    }
}