@isTest
public class Test_WS_SerialNumber_Check {

    public static testMethod void Test_WS(){
		
        String seriale = '';
        String codiceContratto = '';
        String tipoServizio = '';
        
        WS_SerialNumber_Check.getProductCode(seriale, codiceContratto, tipoServizio);
        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];
    	
    	Test.startTest();
            Test.setMock(WebServiceMock.class, new Mock_WebService());
            //Valorizzo il prodotto che il WS mi restituirà
            Mock_WebService.listProdWsSer.add(prd);
            seriale = 'N12044567';
            List<Z_CodiciContratto__c> codContrattoList = [select id, name from Z_CodiciContratto__c limit 1];
            if(!codContrattoList.isEmpty())
                codiceContratto = codContrattoList[0].Name;
            tipoServizio = '21';
            
            WS_SerialNumber_Check.getProductCode(seriale, codiceContratto, tipoServizio);
        Test.stopTest();
    }
    @testSetup
    static void generateData(){
        
        //Creazione Account
        //Creazione nazione
        Z_Nazione__c nazione = TestMethod_Data.createNazione();
        insert nazione;
        
        Z_CAP__c cap    = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        
        TestMethod_Data.createCampaignCustomSetting();
        
        GestioneParcoClienti__c gpc = new GestioneParcoClienti__c();
  		gpc.flag_disattiva_trigger_e_reg_conv__c = true;
 		insert gpc;
        
        //Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        //insert acc;
        List<Account> listAcc = new List<Account>(); 
        Account acc = TestMethod_Data.createAccount();
        listAcc.add(acc);
        
        insert listAcc;
        WFCAFGUtilities.stop = false;
        
        //Creazione contatto
        Contact con = TestMethod_Data.creaContact();
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //03/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        con.AccountId = acc.Id;
        insert con;
        WFCAFGUtilities.stop = false;
        
        //Creazione lead
        Lead lea = TestMethod_Data.creaLead();
        insert lea;
        WFCAFGUtilities.stop = false;
        
        //Creazione custom setting
        TestMethod_Data.createUtilityCustomSetting();
        
        Z_RichiestaCodiceContratto__c richCodContr = testMethod_Data.createRichiestaCodiceContratto();
        insert richCodContr;
        if(richCodContr.Id != null){
            Z_CodiciContratto__c codContr = testMethod_Data.createCodiciContratto(richCodContr);
            insert codContr;
        }
        Asset impianto = testMethod_Data.createImpiantoNOContratto(acc, acc);
        insert impianto;
        
        //if(impianto.Id != null){
        //    Contract contr =  testMethod_Data.createContrattoInst(impianto, cost.tipoContratto31);
        //    contr.status = cost.CONTRACT_STATUS_ATTIVATO;
        //    contr.Name = 'serialNum';
        //    insert contr;
        //}
        
        //Creazione Prodotto
        String prodCode = String.valueof((Math.random()*10000000));
        Product2 prd = TestMethod_Data.createProdotto('prod name', prodCode, true);
        insert prd;
    }
}