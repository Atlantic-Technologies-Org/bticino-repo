@isTest
public class Test_Contratti {

    //Copre classi
    // - ContrattoUPSController
    // - Contratto_Handler
    static testMethod void ContrattoUPSController() {
        
        Date dtToday = date.today();
        List<Account> listAcc = [select id
                                from Account];
        
        //Creazione impianto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(listAcc[0], listAcc[1]);         
        insert imp;  
               
        //Creazione contratto
        integer days = 180;
        Contract contr = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        contr.Z_Data_Scadenza__c            = dtToday.addDays(days);
        contr.Z_Intervallo_di_Allert__c     = ''+days;
        contr.Z_Codice_Prodotto__c = [Select Id
                                    From Product2
                                    Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and 
                                        IsActive=true limit 1].Id;
        contr.Z_Serial_Number_UM__c = 'fake value';       
        insert contr;
        
        ContrattoUPSController cupsCtrl = new ContrattoUPSController(new ApexPages.StandardController(contr));
        
        Contratto_Handler.allegaContratto(contr.Id);        
    }   
    
    @testSetup
    static void generateData(){
        
        //Creazione preventivatori
        List<Z_Preventivista__c> listPrev= TestMethod_Data.createPreventivisti();
        insert listPrev;

        //Creazione Prodotti
        List<Product2> listProd1 = new List<Product2>();
        List<Product2> listProd2 = new List<Product2>();
        List<Product2> listProd3 = new List<Product2>();
        List<Product2> listProd4 = new List<Product2>();
        List<Product2> listProd5 = new List<Product2>();
        
        TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

        List<Product2> listArt = new List<Product2>{listProd5[0],listProd5[100],listProd5[120],listProd5[150]};
        
        //Creazione custom setting Richiesta Preventivo
        TestMethod_Data.createRichPrevCustomSetting();
        
        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        
        //TestMethod_Data.createIncidenze(); 
        
        //Creazione cliente installatore
        Account accInst = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert accInst;
        
        //Creazione cliente finale
        Account accFin = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert accFin;
        
    }
}