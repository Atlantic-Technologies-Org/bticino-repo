@isTest
public class Test_BS_CreaRigheMDN {
    static testMethod void creaRigheMDNMethods(){
        //BICSWITCHON
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;

        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        //Generazione account partner
        //BICSWITCHON
       /* Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;*/
        //Forzatura id Cliente affinché sia cliente BT
        //BICSWITCHON
        /*acc.Z_IdCliente__c = Cost.IDClienteBT;
        update acc;*/

        Account acc1 = new Account();
        acc1.Z_Da_Prospect__c = true;
        acc1.Z_Codice_Servizi__c= '12345';
        acc1.Z_Descrizione_Nazione__c = nazione.Id;
        acc1.Z_Stato_Fatt__c = false;
        acc1.Name = 'TheAccount'+Date.Today();
        acc1.Z_Partita_IVA__c = '09315660960';//BICSWITCHON vecchio valore 00182541005
        acc1.Z_Codice_Fiscale__c = '';
        acc1.BillingStreet = 'VIA PROVA 27';
        acc1.BillingCity = 'VARESE';
        acc1.BillingPostalCode = '21100';
        acc1.BillingState = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_CAP_Sede_Legale__c = '21019';
        acc1.Z_Localita_sede_legale__c = 'VARESE';
        acc1.Z_Provincia_sede_legale__c = 'VA';
        acc1.BillingCountry = 'IT';
        //acc.Z_Macrocategoria__c = 'ST';
        acc1.Z_MacroCat__c = 'GG';
        acc1.Z_IdCliente__c='01-123';
        acc1.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc1.sede_invio_NC__c = true;//BICSWITCHON
        acc1.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc1;

        List<RecordType> rtList = [SELECT Id FROM RecordType WHERE SobjectType = 'Trattativa__c' AND DeveloperName = 'Bozza' LIMIT 1];
        String recordTypeIdBozza = rtList[0].Id;

        Date periodoDal = Date.today();
        Date periodoAl = periodoDal.addDays(2);

        Trattativa__c trattativa = new Trattativa__c();
        trattativa.Tipo_Trattativa__c = '06';
		trattativa.Modalita_Recupero__c = '	MR01';
		trattativa.Motivo_Spesa__c = '07';
		trattativa.Canale__c = 'Sell out';
		trattativa.RecordTypeId = recordTypeIdBozza;
		trattativa.Famiglia_Articolo__c = 'Famiglia';
		trattativa.Descrizione__c = 'Questa non è una trattativa';
		trattativa.Cliente__c = acc1.Id; //BICSWITCHON vecchio vaalore acc.Id
		trattativa.Periodo_Dal__c = periodoDal;
		trattativa.Periodo_Al__c = periodoAl;
        trattativa.GG_Punto_Vendita__c = acc1.Id;
        trattativa.Sede_Invio_MO_NC__c = acc1.Id;
        insert trattativa;

        Pricebook2 standardPricebook = new Pricebook2(
        	Id = Test.getStandardPricebookId(),
        	IsActive = true
        );
        Pricebook2 testPricebook = new Pricebook2(
        	Name = 'test',
        	IsActive = true
        );
        insert testPricebook;
        Product2 testProduct = new Product2(
        	Name = 'Test Product',
        	IsActive = true
        );
        insert testProduct;
        PricebookEntry testPbe = new PricebookEntry(
        	Pricebook2Id = testPricebook.Id,
        	Product2Id = testProduct.Id,
        	UnitPrice = 100,
        	IsActive = true
        );
        insert testPbe;

        List<Product2> prodList = new List<Product2>();
        prodList.add(testProduct);

        BS_CreaRigheMDN.creaRigheMDN(trattativa.Id,prodList);
        
    }


}