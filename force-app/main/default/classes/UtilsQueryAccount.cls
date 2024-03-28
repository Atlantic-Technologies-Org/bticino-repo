/**
 * Public class to Manage queries on Account object
 *
 * @author Gianluca Tessitore
 * @lastUpdate 10/03/2017
 */
public without sharing class UtilsQueryAccount {

    private static String BTICINO_PIVA = 'IT10991860155';

    /**
     * Method to get Account List by Name, Comune and Provincia
     * @param  ragioneSociale [description]
     * @param  comune         [description]
     * @param  provincia      [description]
     * @return                [description]
     */
    public static List<Account> getAccountListByRagioneSocialeAndComuneAndProvincia(String ragioneSociale, String comune, String provincia) {

        return [SELECT Id FROM Account WHERE Name = :ragioneSociale AND BillingCity = :comune AND BillingState = :provincia];
    }

    /**
     * Private method to update Account information
     * @param accountId          [description]
     * @param webServiceResponse [description]
     */
    public static void updateAccountInformation(WS_IAM_CreazioneAnagrafica.AnagraficaRequest inputAnagrafica, WS_IAM_CreazioneAnagrafica.Response webServiceResponse) {
        System.debug('UtilsQueryAccount.updateAccountInformation(): start');

        System.debug('UtilsQueryAccount.updateAccountInformation(): request is ' + inputAnagrafica);

        List<Account> accountList = new List<Account>();

        if(String.isNotBlank(inputAnagrafica.accountId)){

            accountList = UtilsSObject.getObjectById(inputAnagrafica.accountId);

        }else{
            return;
        }

        System.debug('UtilsQueryAccount.updateAccountInformation(): accountList is ' + accountList);

        List<Z_Portale__c> portalList = [SELECT Z_Area_di_competenza__c FROM Z_Portale__c WHERE Id = :inputAnagrafica.portaleId];

        Account account = !UtilsSObject.isObjectBlank(accountList) && !accountList.isEmpty() ? accountList.get(0) : new Account();

        SavePoint savePtn = Database.setSavePoint();

        //Boolean flag to check if account is upsertable
        Boolean pIvaChecked  = true;
        Boolean isUpsertable = true;

        if (!UtilsSObject.isObjectBlank(account) && String.isNotBlank(account.Id)) {

            System.debug('UtilsQueryAccount.updateAccountInformation(): account is ' + account);

            String paramPIVA = String.isNotBlank(account.Z_Partita_IVA__c) ? account.Z_Partita_IVA__c : '';

            if(String.isNotBlank(paramPIVA)){

                pIvaChecked = BTICINO_PIVA.containsIgnoreCase(paramPIVA) || BTICINO_PIVA.equalsIgnoreCase(paramPIVA);
            
            }else if(String.isNotBlank(inputAnagrafica.partitaiva)){

                pIvaChecked = BTICINO_PIVA.containsIgnoreCase(inputAnagrafica.partitaiva) || BTICINO_PIVA.equalsIgnoreCase(inputAnagrafica.partitaiva);
            }else{

                pIvaChecked = false;
            }

            isUpsertable = !account.Z_Stato_Fatt__c || 'GG'.equalsIgnoreCase(account.Z_MacroCat__c) || pIvaChecked ? false : true;

            //Check if Account is upsertable
            if(!isUpsertable){
                return;
            }

            account.Z_Codice_Fiscale__c  = String.isNotBlank(inputAnagrafica.codicefiscale) ? inputAnagrafica.codicefiscale : account.Z_Codice_Fiscale__c;

            if (String.isBlank(account.Z_Partita_IVA__c) || account.Z_Stato_Fatt__c) {

                account.Z_Partita_IVA__c = String.isNotBlank(inputAnagrafica.partitaiva) ? inputAnagrafica.partitaiva : account.Z_Partita_IVA__c;
            }

            if (account.Z_Stato_Fatt__c) {

                account.BillingStreet          = String.isNotBlank(inputAnagrafica.indirizzo)       ? inputAnagrafica.indirizzo       : account.BillingStreet;
                account.BillingCity            = String.isNotBlank(inputAnagrafica.localita)        ? inputAnagrafica.localita        : account.BillingCity;
                account.BillingState           = String.isNotBlank(inputAnagrafica.provincia)       ? inputAnagrafica.provincia       : account.BillingState;
                account.BillingCountry         = String.isNotBlank(inputAnagrafica.nazione)         ? inputAnagrafica.nazione         : account.BillingCountry;
                account.BillingPostalCode      = String.isNotBlank(inputAnagrafica.cap)             ? inputAnagrafica.cap             : account.BillingPostalCode;
                account.ADSF__HouseNumber__c   = String.isNotBlank(inputAnagrafica.numeroIndirizzo) ? inputAnagrafica.numeroIndirizzo : account.ADSF__HouseNumber__c;
            }
        }

        List<Account> duplicated = [SELECT Id
                                    FROM   Account
                                    WHERE  Name = :inputAnagrafica.ragsociale AND
                                            BillingCity  = :inputAnagrafica.localita   AND
                                                    BillingState = :inputAnagrafica.provincia AND
                                                            Id != :account.Id];

        account.Z_Codice_Fiscale__c    = String.isNotBlank(inputAnagrafica.codicefiscale)   ? inputAnagrafica.codicefiscale   : account.Z_Codice_Fiscale__c;
        account.Z_Partita_IVA__c       = String.isNotBlank(inputAnagrafica.partitaiva)      ? inputAnagrafica.partitaiva      : account.Z_Partita_IVA__c;
        account.Name                   = String.isNotBlank(inputAnagrafica.ragsociale)      ? inputAnagrafica.ragsociale      : account.Name;
        account.BillingStreet          = String.isNotBlank(inputAnagrafica.indirizzo)       ? inputAnagrafica.indirizzo       : account.BillingStreet;
        account.BillingPostalCode      = String.isNotBlank(inputAnagrafica.cap)             ? inputAnagrafica.cap             : account.BillingPostalCode;
        account.BillingCity            = String.isNotBlank(inputAnagrafica.localita)        ? inputAnagrafica.localita        : account.BillingCity;
        account.BillingState           = String.isNotBlank(inputAnagrafica.provincia)       ? inputAnagrafica.provincia       : account.BillingState;
        account.BillingCountry         = String.isNotBlank(inputAnagrafica.nazione)         ? inputAnagrafica.nazione         : account.BillingCountry;
        account.Z_Macrocategoria__c    = String.isNotBlank(inputAnagrafica.professione)     ? inputAnagrafica.professione     : account.Z_Macrocategoria__c;
      //account.Z_Posta_Elettronica__c = String.isNotBlank(inputAnagrafica.login)           ? inputAnagrafica.login           : account.Z_Posta_Elettronica__c;
        account.BillingPostalCode      = String.isNotBlank(inputAnagrafica.cap)             ? inputAnagrafica.cap             : account.BillingPostalCode;

        account.Z_Canale_Territori__c  = !UtilsSObject.isObjectBlank(portalList) && !portalList.isEmpty() ? portalList.get(0).Z_Area_di_competenza__c : '';
        account.Z_DuplicatoIAM__c      = !UtilsSObject.isObjectBlank(duplicated) && !duplicated.isEmpty() ? true : false;
        account.Z_ClienteOriginale__c  = !UtilsSObject.isObjectBlank(duplicated) && !duplicated.isEmpty() ? duplicated.get(0).Id : null;

        //Try to INSERT/UPDATE Account
        try {

            upsert(account);

            System.debug('UtilsQueryAccount..updateContact(): Account created successfully!');

        } catch (System.DmlException ex) {

            Database.rollback(savePtn);
            webServiceResponse.err = new WS_IAM_CreazioneAnagrafica.Error('9', 'Inserimento Account fallito per il seguente motivo: ' + ex.getMessage());

            System.debug('UtilsQueryAccount.updateContact(): error during Account insert, exception is ' + ex.getMessage() + ', ' + ex.getLineNumber());
        }

        System.debug('UtilsQueryAccount.updateAccountInformation(): end');
    }

}