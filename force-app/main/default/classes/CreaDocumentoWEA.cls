/**
 * Created by ftrapani on 09/12/2019.
 */

public class CreaDocumentoWEA {

    @AuraEnabled
    public static Boolean verifyPermissionUser() {
        Boolean returnPermission = true;
        Util.PermissionReport pReport = Util.HasCreatePermission('Z_WEA_Documenti__c', UserInfo.getUserId());
        if (pReport.HasPermission) {
            if (pReport.IsProfile) {
                System.debug('You have create permission via profile ' + pReport.Label);
                returnPermission = false;
            } else {
                System.debug('You have create permission via permission set ' + pReport.Label);
                returnPermission = false;
            }
        } else {
            System.debug('You do not have create permission');
            //returnPermission = 'N';
        }
        return returnPermission;
    }

    @AuraEnabled
    public static String popolaRecord(Id idAccount) {
        Boolean isError = false;
        String  dmOrig = '';
        String  mfOrig= '';
        String  baOrig = '';
        String errorMessage = '';
        List<Z_Destinazioni_Merce__c> ldm = new List<Z_Destinazioni_Merce__c>();
        List<Z_Macrofamiglia_Fatturata__c> lmf = new List<Z_Macrofamiglia_Fatturata__c>();
        List<Z_Banca_Cliente_Fatturabile__c> lba = new List<Z_Banca_Cliente_Fatturabile__c>();

        List<Z_Destinazioni_Merce__c> ldmProc = new List<Z_Destinazioni_Merce__c>();
        List<Z_Macrofamiglia_Fatturata__c> lmfProc = new List<Z_Macrofamiglia_Fatturata__c>();
        List<Z_Banca_Cliente_Fatturabile__c> lbaProc = new List<Z_Banca_Cliente_Fatturabile__c>();

        Z_WEA_Documenti__c docWea = new Z_WEA_Documenti__c();


        // Recupero l'ID DM, ID MT e ID BA
        Integer cont = 0;
        Integer contMF = 0;
        Integer contBA = 0;
        String destM;
        String macroF;
        String bancaCF;
        ldm = [Select Id, Name, Z_Stato_DestMerce__c, LastModifiedDate From Z_Destinazioni_Merce__c Where Account__c = :idAccount];
        lmf = [Select Id, Name, Z_Stato_MacroFam__c, LastModifiedDate From Z_Macrofamiglia_Fatturata__c Where Z_Account__c = :idAccount];
        lba = [Select Id, Z_ID_BA__c, Z_Stato_Banca__c, LastModifiedDate From Z_Banca_Cliente_Fatturabile__c Where Z_Account__c = :idAccount];
        if(!ldm.isEmpty()) {
            for(Z_Destinazioni_Merce__c dm : ldm) {
                if(dm.Z_Stato_DestMerce__c == false) {
                    cont++;
                    //destM = dm.Name;
                    //dmOrig = dm;
                    if(destM != null) {
                        destM += dm.Name +';';
                    } else {
                        destM = dm.Name +';';
                    }
                }
            }
            if(cont > 0) {
                destM = destM.subString(0,destM.length() - 1);
                dmOrig = destM;
            } else {
                // Ricavo le destMerce esistenti e già processate
                ldmProc = [Select Id, Name, Z_Stato_DestMerce__c, LastModifiedDate From Z_Destinazioni_Merce__c
                Where Account__c = :idAccount Order By LastModifiedDate DESC];
            }
        }
        if(!lmf.isEmpty()) {
            for(Z_Macrofamiglia_Fatturata__c mf : lmf) {
                if(mf.Z_Stato_MacroFam__c == false) {
                    contMF++;
                    if(macroF != null) {
                        macroF += mf.Name +';';
                    } else {
                        macroF = mf.Name +';';
                    }
                }
            }
            if(contMF > 0) {
                macroF = macroF.subString(0,macroF.length() - 1);
                mfOrig = macroF;
            } else {
                // Ricavo le macroFam esistenti e già processate
                lmfProc = [Select Id, Name, Z_Stato_MacroFam__c, LastModifiedDate From Z_Macrofamiglia_Fatturata__c
                Where Z_Account__c = :idAccount Order By LastModifiedDate DESC];
            }
        }
        if(!lba.isEmpty()) {
            for(Z_Banca_Cliente_Fatturabile__c ba : lba) {
                if(ba.Z_Stato_Banca__c == false) {
                    contBA++;
                    //bancaCF = ba.Z_ID_BA__c;
                    //baOrig = ba;
                    if(bancaCF != null) {
                        bancaCF += ba.Z_ID_BA__c +';';
                    } else {
                        bancaCF = ba.Z_ID_BA__c +';';
                    }
                }
            }
            if(contBA > 0) {
                bancaCF = bancaCF.subString(0,bancaCF.length() - 1);
                baOrig = bancaCF;
            } else {
                // Ricavo le banche esistenti e già processate
                lbaProc = [Select Id, Name, Z_ID_BA__c, Z_Stato_Banca__c, LastModifiedDate From Z_Banca_Cliente_Fatturabile__c
                Where Z_Account__c = :idAccount Order By LastModifiedDate DESC];
            }
        }

        // Se non esistono DM, MF e BA da processare...
        if(cont == 0 && contMF == 0 && contBA == 0) {

            // Solo GDPE (e DSI) può inserire anche se tutto processato perché in Anagrafica Base
            //26/06/2018:ABorsani:rimosso campo Z_Region_Utente__c in quanto non usato CRM-1073: nuova org vendita
            User us = [Select Id, Name, Alias, Profile.Name
            From User
            Where Id = :UserInfo.GetUserId()];

            String uR = [Select Id, Name
            From UserRole
            Where Id = :UserInfo.getUserRoleId()].Name;

            User uGDPe = [Select Id, Name
            From User
            Where alias = :Cost.DOCWEA_ALIAS_UTEGDPE];

            //uR != Cost.RUOLO_DSI
            if(us.Profile.Name != Cost.Profile_Name_Amm && us.Profile.Name != 'System Administrator' && UserInfo.getUserId() != uGDPe.Id) {
                errorMessage ='Impossibile inserire un documento perché non esiste una Destinazione Merce, una Banca o una Macrofamiglia Trattata non processate a cui associarlo!';
                //SystemMessage.messageWarning('Impossibile inserire un documento perché non esiste una Destinazione Merce, una Banca o una Macrofamiglia Trattata non processate a cui associarlo!');
                isError = true;
                //return null;
            } else {

                // ... se non c'é nulla di DM, MF e BA già processate nemmeno GDPE può inserire Documenti...
                if(ldmProc.isEmpty() && lmfProc.isEmpty() && lbaProc.isEmpty()) {
                    errorMessage = 'Impossibile inserire un documento perché non esiste una Destinazione Merce, una Banca o una Macrofamiglia Trattata processate a cui associarlo!';
                //    SystemMessage.messageWarning('Impossibile inserire un documento perché non esiste una Destinazione Merce, una Banca o una Macrofamiglia Trattata processate a cui associarlo!');
                    isError = true;
                 //   return null;
                } else {

                    // ... altrimenti recupero gli DM, MF e BA processati per ultimi e prendo il/i più recente/i
                    DateTime dtdmProc;
                    String dmName;
                    Boolean dmIsLast = false;
                    if(!ldmProc.isEmpty()) { dtdmProc = ldmProc.get(0).LastModifiedDate; dmName = ldmProc.get(0).Name; }
                    DateTime dtmfProc;
                    String mfName;
                    Boolean mfIsLast = false;
                    if(!lmfProc.isEmpty()) { dtmfProc = lmfProc.get(0).LastModifiedDate; mfName = lmfProc.get(0).Name; }
                    DateTime dtbaProc;
                    String baName;
                    Boolean baIsLast = false;
                    if(!lbaProc.isEmpty()) { dtbaProc = lbaProc.get(0).LastModifiedDate; baName = lbaProc.get(0).Z_ID_BA__c; }
                    if(dtdmProc != null && dtmfProc != null && dtbaProc != null) {
                        if(dtdmProc > dtmfProc) {
                            if(dtdmProc > dtbaProc) { dmIsLast = true; } else { baIsLast = true; }
                        } else if(dtdmProc < dtmfProc) {
                            if(dtmfProc > dtbaProc) { mfIsLast = true; } else { baIsLast = true; }
                        } else if(dtdmProc == dtmfProc) {
                            if(dtdmProc > dtbaProc) { mfIsLast = true; dmIsLast = true;}
                            else if(dtdmProc < dtbaProc) { baIsLast = true; }
                            else if(dtdmProc == dtbaProc) { mfIsLast = true; dmIsLast = true; baIsLast = true; }
                        }
                    } else if(dtdmProc != null && dtmfProc != null && dtbaProc == null) {
                        if(dtdmProc > dtmfProc) { dmIsLast = true; }
                        else if(dtdmProc < dtmfProc) { mfIsLast = true;  }
                        else { dmIsLast = true;  mfIsLast = true; }
                    } else if(dtmfProc != null && dtbaProc != null && dtmfProc == null) {
                        if(dtmfProc > dtbaProc ) {  mfIsLast = true; }
                        else if(dtmfProc < dtbaProc ) { baIsLast = true; }
                        else {  mfIsLast = true; baIsLast = true; }
                    } else if(dtdmProc != null && dtbaProc != null && dtmfProc == null) {
                        if(dtdmProc > dtbaProc ) { dmIsLast = true; }
                        else if(dtdmProc < dtbaProc ) { baIsLast = true;  }
                        else { dmIsLast = true; baIsLast = true;  }
                    } else if(dtdmProc != null && dtmfProc == null && dtbaProc == null ) {
                        dmIsLast = true;
                    } else if(dtdmProc == null && dtmfProc != null && dtbaProc == null ) {
                        mfIsLast = true;
                    } else if(dtdmProc == null && dtmfProc == null &&  dtbaProc != null) {
                        baIsLast = true;
                    }

                    // Forzo i valori processati più recenti recuperati di Account, DM, MF, BA
                    if(dmIsLast) { docWea.Z_ID_DM__c = dmName; dmOrig = dmName; }
                    if(mfIsLast) { docWea.Z_ID_MF__c = mfName; mfOrig = mfName; }
                    if(baIsLast) { docWea.Z_ID_BA__c = baName; baOrig = baName; }
                    docWea.Account__c = idAccount;

                }
            }
            /*} else if(cont > 1 || contBA > 1) {
                SystemMessage.messageWarning('Impossibile inserire un documento perché esiste più di una Destinazione Merce o più di una Banca non processate a cui associarlo!');
                isError = true;
                return null;*/
        } else {
            // Forzo i valori recuperati di Account, DM, MF, BA
            docWea.Z_ID_MF__c = macroF;
            docWea.Z_ID_DM__c = destM;
            docWea.Z_ID_BA__c = bancaCF;
            docWea.Account__c = idAccount;

            // Nel caso di utente con ruolo SEG o con profilo STO BO WEA forzo il tipo documento a Carta Intestata e l'utente
            String uR = [Select Id, Name From UserRole Where Id = :UserInfo.getUserRoleId()].Name;
            String uP = [Select Id, Name From Profile Where Id = :UserInfo.getProfileId()].Name;
            if(uR.startsWith('SEG-') || uP==Cost.STC_BO_WEA_PROFILE_NAME) { docWea.Z_Tipo_Documenti__c = Cost.DOCWEA_CARTA_INTESTATA; docWea.Z_Utente_Inseritore__c = UserInfo.getName(); }

        }

        Map<String, Object> obj = new Map<String, Object>();
        obj.put('errorMessage', errorMessage);
        obj.put('docWea', docWea);
        System.debug(JSON.Serialize(obj));

       // String formattedReturnDocument = '{'


        return JSON.Serialize(obj);
    }
    @AuraEnabled
    public static Z_WEA_Documenti__c salvaDoc(Z_WEA_Documenti__c docWEA) {
        try{
            system.debug('docWea ' + docWEA);
            insert docWEA;

        } catch (DMLException e ) {
            System.debug('errore ' + e.getMessage());
            String errorMessage = e.getMessage();
            //Integer occurence;
            if (e.getMessage().contains('FIELD_CUSTOM_VALIDATION_EXCEPTION')) {
                System.debug('errore con FIELD_CUSTOM_VALIDATION_EXCEPTION' );
                if(e.getMessage().startsWith('FIELD_CUSTOM_VALIDATION_EXCEPTION')){
                    //occurence = ;
                    //errorMessage = ;
                    //System.debug('errorMessage 1 ' + errorMessage);
                    //occurence = ;
                    errorMessage = errorMessage.mid(0, ((errorMessage.mid((errorMessage.indexOf('FIELD_CUSTOM_VALIDATION_EXCEPTION,') + 34), errorMessage.length())).lastIndexOf(':')));
                    System.debug('errorMessage 2 ' + errorMessage);
                } else {
                    //errorMessage = ;
                    //errorMessage = (errorMessage.split('FIELD_CUSTOM_VALIDATION_EXCEPTION')[1]).substring(1,errorMessage.length());

                }

                System.debug('errorMessage 2 ' + errorMessage);
            } else {
                errorMessage = e.getMessage();
                System.debug('errorMessage else ' + errorMessage);
            }
            throw new aurahandledException(errorMessage);

        }
        return docWEA;
    }



}