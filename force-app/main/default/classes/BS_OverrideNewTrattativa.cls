/*Classe di test::Test_BS_OverrideNewTrattativa*/
public class BS_OverrideNewTrattativa{

    /*Vengono mostrati i tipi trattativa disponibili in base alla query fatta nella consolle MDN:
    vanno escluse quelle con blocco creazione contenente la data corrente e le sell-in (è possibile vedere sull'oggetto Z_MDN se una trattativa è Sell-in) codice z_mdn
    Per la Maschera PN è default la Prezzo Netto (10) Se VD__c = TRUE è default Trattaiva VD (12?) - CALCOLO LE DIPENDENZE; LO UTILIZZO SOLO NEL COMPONENTE*/
    @AuraEnabled
    public static Map<Map<String,String>,Map<String,String>> dependentPicklistTrattativa(String whichDependent){

        String isWizard = '', isNewOverride = '', isIdTrattativa='';
        if(whichDependent=='isNewOverride'){
            isWizard = '';
            isNewOverride = 'true';
            isIdTrattativa='';
        } else if(whichDependent=='isGlobalButton'){
            isWizard = '';
            isNewOverride = '';
            isIdTrattativa='true';
        } else {
            isWizard = 'true';
            isNewOverride = '';
            isIdTrattativa='';
        }
        Map<Map<String,String>,Map<String,String>> mappaDependentPicklist = UtilTrattativa.caricaPicklistDipendentiTrattativa(isWizard,isNewOverride,isIdTrattativa);
        return mappaDependentPicklist;
    }

    @AuraEnabled
    public static String calcolaMotivoSpesa(String objectType, String controllerName, String dependentFieldName, String parentValue){

        String dependentItems = UtilTrattativa.getWrapperToDisplayJSON(objectType, controllerName, dependentFieldName);
        return dependentItems;
    }

    @AuraEnabled
    public static Boolean verifyIsGG(Id clienteId, String tipoTrattativa){

        String queryString = 'SELECT Id, Z_Stato_Fatt__c FROM Account WHERE Id = :clienteId  AND Z_Stato_Cliente__c = \'Attivo\' AND (Z_MacroCat__c = \'GG\' OR Z_MacroCat__c = \'IQ\' OR Z_MacroCat__c = \'RIV\')';

        if(tipoTrattativa=='08'){
            queryString+=' AND Z_Stato_Fatt__c = false';
        }

        queryString+=' LIMIT 1';

        List<Account> cliente = Database.query(queryString);

        return cliente.size()>0?false:true;
    }

    @AuraEnabled
    public static Boolean isGGAccount(Id clienteId){

        String queryString = 'SELECT Id, Z_Stato_Fatt__c FROM Account WHERE Id = :clienteId AND Z_MacroCat__c = \'GG\' AND Z_Stato_Fatt__c = false AND Z_Stato_Cliente__c = \'Attivo\' LIMIT 1';

        List<Account> cliente = Database.query(queryString);

        return cliente.size()>0?true:false;
    }

    @AuraEnabled
    public static RecordType recuperaRecordtypeBozza(){

        RecordType bozzaRT = [SELECT Id, Name FROM RecordType WHERE SobjectType = 'Trattativa__c' AND DeveloperName='Bozza' LIMIT 1];
        return bozzaRT;
    }


    @AuraEnabled
    public static String recuperaRecordtypeSpeedOpty(){

        String speedRT = [SELECT Id FROM RecordType WHERE SobjectType = 'Opportunity' AND DeveloperName='OpportunitaVeloce'].Id;
        return speedRT;
    }

    @AuraEnabled
    public static Opportunity salvaOpty(Opportunity opty){
    Date endDate = date.newinstance(opty.CloseDate.year(),
                                opty.CloseDate.Month(),
                                opty.CloseDate.Day()).addDays(1);

       TimeZone tz = UserInfo.getTimeZone();
        System.debug('Display name: ' + tz);
    System.debug('Offset: ' + tz.getOffset(opty.CloseDate));
    system.debug('salvaOpty ' + opty);
    system.debug('closestring ' + String.ValueOf(opty.CloseDate));
       if(String.ValueOf(opty.CloseDate)==String.ValueOf(Date.today().addDays(-1))){
           opty.CloseDate = endDate;
       }
        try {
            insert opty;

    } catch (DMLException e ) {
            String errorMessage = e.getMessage();
            //Integer occurence;
            if (e.getMessage().contains('FIELD_CUSTOM_VALIDATION_EXCEPTION')){
               // occurence = errorMessage.indexOf('FIELD_CUSTOM_VALIDATION_EXCEPTION,') + 34;
               // errorMessage = errorMessage.mid((errorMessage.indexOf('FIELD_CUSTOM_VALIDATION_EXCEPTION,') + 34), errorMessage.length());
                //occurence = (errorMessage.mid((errorMessage.indexOf('FIELD_CUSTOM_VALIDATION_EXCEPTION,') + 34), errorMessage.length())).lastIndexOf(':');
                errorMessage = errorMessage.mid(0, (errorMessage.mid((errorMessage.indexOf('FIELD_CUSTOM_VALIDATION_EXCEPTION,') + 34), errorMessage.length())).lastIndexOf(':'));
            }

            throw new aurahandledException(errorMessage);
        }
        return opty;
    }

    @AuraEnabled
    public static Trattativa__c salvaTrattativa(Trattativa__c trattativa){

        User currentUser = [Select Id,Z_Area__c from User where Id=:Userinfo.getuserId() LIMIT 1];


        Date endDate = date.newinstance(trattativa.Periodo_Al__c.year(),
                                trattativa.Periodo_Al__c.Month(),
                                trattativa.Periodo_Al__c.Day()).addDays(1);

        Date fromDate = date.newinstance(trattativa.Periodo_Dal__c.year(),
                                trattativa.Periodo_Dal__c.Month(),
                                trattativa.Periodo_Dal__c.Day()).addDays(1);
        try {


        if(String.ValueOf(trattativa.Periodo_Al__c)==String.ValueOf(Date.today().addDays(-1))){
            trattativa.Periodo_Al__c = endDate;
        }

        if(String.ValueOf(trattativa.Periodo_Dal__c)==String.ValueOf(Date.today().addDays(-2))){
            trattativa.Periodo_Dal__c= fromDate;
        }
        system.debug('debug trattativa ' + trattativa);
        trattativa.GG_Punto_Vendita__r  = null;
        trattativa.Cliente__r  = null;
        trattativa.Sede_Invio_MO_NC__r  = null;
        trattativa.CampaignId__r  = null;
        trattativa.Area_Competenza__c= currentUser.Z_Area__c;

        trattativa.Anno_Dal__c =String.valueOf(trattativa.Periodo_Dal__c.year());
        trattativa.Anno_Al__c =String.valueOf(trattativa.Periodo_Al__c.year());

        String meseDal = trattativa.Periodo_Dal__c.Month()<10?'0'+String.valueOf(trattativa.Periodo_Dal__c.Month()):String.valueOf(trattativa.Periodo_Dal__c.Month());
        String meseAl = trattativa.Periodo_Al__c.Month()<10?'0'+String.valueOf(trattativa.Periodo_Al__c.Month()):String.valueOf(trattativa.Periodo_Al__c.Month());

        trattativa.Mese_Dal__c =meseDal;
        trattativa.Mese_Al__c =meseAl;

        insert trattativa;
        } catch (DMLException ex){
            String errorMessage = ex.getMessage();
            Integer occurence;
            if (ex.getMessage().contains('FIELD_CUSTOM_VALIDATION_EXCEPTION')){
                // errorMessage = ;
                //occurence = ;
                errorMessage = errorMessage.mid(0, ((errorMessage.mid((errorMessage.indexOf('FIELD_CUSTOM_VALIDATION_EXCEPTION,') + 34), errorMessage.length())).lastIndexOf(':')));
            }

            throw new aurahandledException(errorMessage);
        }catch (Exception e ) {
            throw new aurahandledException(e.getmessage());
        }
        return trattativa;
    }


    @AuraEnabled
    public static Account recuperaAccount(Id idGG){
        Account acc =  [SELECT Name, Id, Z_Sede_MO__c FROM Account WHERE Id = :idGG LIMIT 1];
        Account returnAccount = new Account();
        if(acc!=null && acc.Z_Sede_MO__c!=null){
            returnAccount =  [SELECT Name, Id FROM Account WHERE Id = :acc.Z_Sede_MO__c LIMIT 1];
        }
        return returnAccount;
    }

    // BICSWITCHON 20/07/2020
    @AuraEnabled
    public static Boolean ggObbligatorio(String clienteId, String modRecupero){
        System.debug('modRecupero ' +modRecupero);
        Boolean ggObligatorio = false; 

        String queryString = 'SELECT Id, Z_Stato_Fatt__c, Z_Macrocat__c FROM Account WHERE Id = :clienteId LIMIT 1';
        List<Account> cliente = Database.query(queryString);
        Utility__c utility = Utility__c.getInstance();

        if(cliente.size() > 0  && cliente[0]!= null){
            if(cliente[0].Z_Stato_Fatt__c || (!utility.Macrocategorie__c.contains(cliente[0].Z_MacroCat__c) || modRecupero !='MR01')) {
                ggObligatorio = true;
            }
        }

        return ggObligatorio;
    }

    @AuraEnabled
    public static Account sedeInvio(String clienteId, String modRecupero){
        String queryString = 'SELECT Id, Name, sede_invio_extrasconto__c,Sede_extrasconto__c, Sede_extrasconto__r.Name, sede_invio_NC__c, Sede_NC__c, Sede_NC__r.Name, Z_Flag_SedeOmaggio__c,Z_Sede_MO__c,Z_Sede_MO__r.Name FROM Account WHERE Id = :clienteId LIMIT 1';
        List<Account> listsedeInvio = Database.query(queryString);
        Account sedeInvio;
        if(listsedeInvio.size()>0){
            if(modRecupero == 'MR01' && !listsedeInvio[0].Z_Flag_SedeOmaggio__c){
                sedeInvio = new Account(Id = listsedeInvio[0].Z_Sede_MO__c, Name = listsedeInvio[0].Z_Sede_MO__r.Name );
            }else if(modRecupero == 'MR02' && !listsedeInvio[0].sede_invio_NC__c){
                sedeInvio = new Account(Id = listsedeInvio[0].Sede_NC__c, Name = listsedeInvio[0].Sede_NC__r.Name );
            }else if (modRecupero == 'MR04' && !listsedeInvio[0].sede_invio_extrasconto__c) {
                sedeInvio = new Account(Id = listsedeInvio[0].Sede_extrasconto__c, Name = listsedeInvio[0].Sede_extrasconto__r.Name );
            }else{
                sedeInvio = new Account(Id = listsedeInvio[0].Id, Name = listsedeInvio[0].Name );
            } 
        }
        return sedeInvio;
    }

    @AuraEnabled
    public static String returnUser (){
        String idProfile = Userinfo.getProfileId();
        String nameProfile = [SELECT Id, Name  FROM Profile WHERE Id= :idProfile].Name;
        return nameProfile;
    }

}