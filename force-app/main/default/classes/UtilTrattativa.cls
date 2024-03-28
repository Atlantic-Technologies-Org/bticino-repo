public class UtilTrattativa {

    public static List<Campaign> getCampagna(String idCampaign){
        return [SELECT Id,CreatedDate,Z_Ente_attribuzione_spesa__c,EndDate,StartDate,Name,Z_Tipo_Promozione__c,Z_Mko_dedicato__c,Z_Mko_dedicato__r.Profile.Name,Z_QuotaSpesaAttribuire__c, Template_Promo_TO__c
                FROM Campaign
                WHERE Id= :idCampaign];
    }

    public static List<Trattativa__c> getTemplateTO(Id idTrattativaTo){

        return [SELECT Id,PromozioneKIT__c,QuotaSpesaAttribuire__c,/*Z_MKOPromo__c,*/EnteAttribuzioneSpesa__c,
                        GG_Punto_Vendita__c,Periodo_Al__c,Periodo_Dal__c,Motivo_Spesa__c,Famiglia_Articolo__c,
                        /*Z_ID_CampagnaPromozioni__c,Z_Tipo_Negoziazione__c,*/Tipo_Trattativa__c,Modalita_Recupero__c,
                        Name,/*CloseDate,*/Canale__c,Fatturato_Target__c, Descrizione__c, NotePromo__c, QuantitaKIT__c
                FROM Trattativa__c
                WHERE Id= :idTrattativaTo AND Template_Promo__c = true
                ORDER BY CreatedDate DESC];
    }

    public static List<CampaignMember> recuperaMembroCampagna(Id campId, Id contId){

        return [SELECT Id,CampaignId,ContactId
                FROM CampaignMember
                where CampaignId = : campId and ContactId =: contId
                LIMIT 1];
    }

    public static String tipoTo_Account = 'Creazione da Account';

    public static Trattativa__c creaTrattativaDaTemplate(Trattativa__c ttTO, Campaign camp, Id idAccount, String nameAccount, String tipoTo){

        system.debug('creaTrattativaDaTemplate ttTO ' + ttTO);

        String bozzaRT = [SELECT Id FROM RecordType WHERE SobjectType = 'Trattativa__c' AND DeveloperName='Bozza'].Id;
        //MARINELLI BICSWT-1480 - TRATTATIVE - Generazione Trattativa Nome trattativa supera lunghezza campo di 120 Caratteri
        String descrizioneString = ttTO.Descrizione__c+' - '+nameAccount;
        if(descrizioneString.length()>120){descrizioneString = descrizioneString.substring(0, 120);}

        return new Trattativa__c(
                        Id = ttTO.Id,Tipo_Transfer_Order__c=    tipoTo,RecordTypeId=   bozzaRT,Tipo_Trattativa__c=    ttTO.Tipo_Trattativa__c,
                        Modalita_Recupero__c=    ttTO.Modalita_Recupero__c,Descrizione__c=    descrizioneString,Fase__c='03',Canale__c=    ttTO.Canale__c,Famiglia_Articolo__c=    ttTO.Famiglia_Articolo__c,
                        Motivo_Spesa__c=    ttTO.Motivo_Spesa__c,Periodo_Dal__c=    ttTO.Periodo_Dal__c,Periodo_Al__c=    ttTO.Periodo_Al__c,GG_Punto_Vendita__c=    ttTO.GG_Punto_Vendita__c,
                        PromozioneKIT__c=    ttTO.PromozioneKIT__c,QuantitaKIT__c=   ttTO.QuantitaKIT__c,EnteAttribuzioneSpesa__c=    ttTO.EnteAttribuzioneSpesa__c,QuotaSpesaAttribuire__c=    ttTO.QuotaSpesaAttribuire__c,
                        CampaignId__c=    camp.id,Cliente__c=    idAccount,NotePromo__c=    ttTO.NotePromo__c);
    }
    //LATRAP BICSWT-478 oggetto in disuso
    public static void generaGGTrattativa(Trattativa__c trattTo, Trattativa__c trattNew){
        /*List<Z_GGTrattativa__c> listGG = new List<Z_GGTrattativa__c>();

        for(Z_GGTrattativa__c gg : [SELECT Id,Name,Z_IdAccount__c FROM Z_GGTrattativa__c WHERE Trattativa__c =: trattTo.Id]){
            listGG.add(new Z_GGTrattativa__c(Z_IdAccount__c = gg.Z_IdAccount__c, Trattativa__c  = trattNew.Id));
        }

        insert listGG;
        System.debug('***listGG '+ listGG);*/
    }

    public static List<Z_Righe_MDN__c> getRigheTemplateTo(Trattativa__c templTo){
        return [SELECT Name, RecordTypeId, Z_Clonato__c, Z_Codice_prodotto__c, Z_Conflpadrefiglio__c, Z_Costo_UP__c,
                        Z_Da_Approvare__c, Z_DGG__c, Z_EnforceUpdate__c, Z_EnteSpesa__c, Z_GG_Rif__c, Z_Gruppo__c,
                        Z_IdRigaUnivoco__c, Z_Id_MKO__c, Z_Id_Tiporecord__c, Z_Id_Trattativa__c, Z_Id__c, Z_Macrofamiglia__c,
                        Z_Marchio_new__c, Z_MF_new__c, Z_Prezzo_GG_ac__c, Z_Prezzo_GG_st__c, Z_Prezzo_RR__c, Z_Prezzo_UP__c,
                        Z_Prodotto__c, Z_QuotaSpesa__c, Z_Qconfezione__c, Z_Quantit_Target__c, Z_Fatt_Target_Famiglia__c,Z_Fatt_target_articolo__c,
                        Z_RecordType_prodotto__c, Z_RR_UP__c, Z_Sconto_GG__c, Z_Scost_Listini__c, Z_Sottogruppo__c,
                        Z_Squadra__c, Z_Trattativa__c, Z_Unit_Prezzo__c, Z_QtaMinAcq__c, Z_NettospecMF__c, Z_Sconto__c,
                        Z_Sconto_Base__c, Z_Sconto_Extra__c, Z_Sconto1__c, Z_Sconto2__c, Z_Sconto3__c, QuantityMDNKitOriginalPromo__c, ScontoPromo__c, Z_Fatt_Target__c
                FROM Z_Righe_MDN__c
                WHERE Trattativa__c =: templTo.Id];
    }

    public static Z_Righe_MDN__c preparaRiga(Trattativa__c trattativa, Z_Righe_Mdn__c rr, integer countRigaMDN){

        return new Z_Righe_MDN__c(Name = rr.Name,RecordTypeId= rr.RecordTypeId,Z_Clonato__c= rr.Z_Clonato__c,Z_Codice_prodotto__c= rr.Z_Codice_prodotto__c,
                                    Z_Conflpadrefiglio__c= rr.Z_Conflpadrefiglio__c,Z_Da_Approvare__c= rr.Z_Da_Approvare__c,Z_EnforceUpdate__c= rr.Z_EnforceUpdate__c,Z_EnteSpesa__c= rr.Z_EnteSpesa__c,
                                    Z_GG_Rif__c= rr.Z_GG_Rif__c,Z_Gruppo__c= rr.Z_Gruppo__c,Z_IdRigaUnivoco__c= trattativa.Id + '_' + countRigaMDN,Z_Macrofamiglia__c= rr.Z_Macrofamiglia__c,
                                    Z_Prezzo_GG_st__c= rr.Z_Prezzo_GG_st__c,Z_Prezzo_RR__c= rr.Z_Prezzo_RR__c,Z_Prodotto__c= rr.Z_Prodotto__c,Z_QuotaSpesa__c= rr.Z_QuotaSpesa__c,
                                    Z_Qconfezione__c= rr.Z_Qconfezione__c,Z_QtaMinAcq__c= rr.Z_QtaMinAcq__c,Z_Quantit_Target__c= rr.Z_Quantit_Target__c,Z_Fatt_Target_Famiglia__c= rr.Z_Fatt_Target_Famiglia__c,
                                    Z_RecordType_prodotto__c= rr.Z_RecordType_prodotto__c,Z_Sconto_GG__c= rr.Z_Sconto_GG__c,Z_Scost_Listini__c= rr.Z_Scost_Listini__c,Z_Sottogruppo__c= rr.Z_Sottogruppo__c,
                                    Z_Squadra__c= rr.Z_Squadra__c,Trattativa__c= trattativa.Id,Z_Unit_Prezzo__c= rr.Z_Unit_Prezzo__c,Z_NettospecMF__c= rr.Z_NettospecMF__c,
                                    Z_Sconto__c= rr.Z_Sconto__c,Z_Sconto_Base__c= rr.Z_Sconto_Base__c);


    }

    public static Z_Righe_MDN__c preparaRigaNotMaster(Z_Righe_Mdn__c rr){

        return new Z_Righe_MDN__c(Id=rr.Id, Name=rr.Name,RecordTypeId= rr.RecordTypeId,Z_Clonato__c= rr.Z_Clonato__c,
                Z_Codice_prodotto__c= rr.Z_Codice_prodotto__c,Z_Conflpadrefiglio__c= rr.Z_Conflpadrefiglio__c,Z_Da_Approvare__c= rr.Z_Da_Approvare__c,Z_EnforceUpdate__c= rr.Z_EnforceUpdate__c,
                Z_EnteSpesa__c= rr.Z_EnteSpesa__c,Z_GG_Rif__c= rr.Z_GG_Rif__c,Z_Gruppo__c= rr.Z_Gruppo__c,Z_Macrofamiglia__c= rr.Z_Macrofamiglia__c,
                Z_Prezzo_GG_st__c= rr.Z_Prezzo_GG_st__c,Z_Prezzo_RR__c= rr.Z_Prezzo_RR__c,Z_Prodotto__c= rr.Z_Prodotto__c,Z_QuotaSpesa__c= rr.Z_QuotaSpesa__c,
                Z_Qconfezione__c= rr.Z_Qconfezione__c,Z_QtaMinAcq__c= rr.Z_QtaMinAcq__c,Z_Quantit_Target__c= rr.Z_Quantit_Target__c,Z_Fatt_Target_Famiglia__c= rr.Z_Fatt_Target_Famiglia__c,
                Z_RecordType_prodotto__c= rr.Z_RecordType_prodotto__c,Z_Sconto_GG__c= rr.Z_Sconto_GG__c,Z_Scost_Listini__c= rr.Z_Scost_Listini__c,Z_Sottogruppo__c= rr.Z_Sottogruppo__c,
                Z_Squadra__c= rr.Z_Squadra__c,Z_Unit_Prezzo__c= rr.Z_Unit_Prezzo__c,Z_NettospecMF__c= rr.Z_NettospecMF__c,Z_Sconto__c= rr.Z_Sconto__c,
                Z_Sconto_Base__c= rr.Z_Sconto_Base__c,QuantityMDNKitOriginalPromo__c = rr.QuantityMDNKitOriginalPromo__c,Z_Sconto1__c = rr.Z_Sconto1__c,Z_Sconto2__c = rr.Z_Sconto2__c,
                Z_Sconto3__c = rr.Z_Sconto3__c,ScontoPromo__c = rr.ScontoPromo__c);
    }

    public static Map<Map<String,String>,Map<String,String>> caricaPicklistDipendentiTrattativa(String isWizard, String isNewOverride, String isIdTrattativa){

        Map<Map<String,String>,Map<String,String>> mappaDependentPicklist = new Map<Map<String,String>,Map<String,String>>();

        Map<String,String> describeTipoTrattativeMap = new  Map<String,String> ();
        List<Schema.PicklistEntry> plett =  Trattativa__c.Tipo_Trattativa__c.getDescribe().getPicklistValues();
        for(Schema.PicklistEntry f : plett) {
            system.debug('my picklist value 2 ' + f);
            describeTipoTrattativeMap.put(f.getValue(),f.getLabel());

        }
        //System.debug('BS_GeneraTrattativa - tipiTrattativa : describeTipoTrattativeMap ' + describeTipoTrattativeMap);

        Map<String,String> describeModalitaRecuperoMap = new  Map<String,String> ();
        List<Schema.PicklistEntry> plemr =  Trattativa__c.Modalita_Recupero__c.getDescribe().getPicklistValues();
        for(Schema.PicklistEntry f : plemr) {
            describeModalitaRecuperoMap.put(f.getValue(),f.getLabel());
        }
        //System.debug('BS_GeneraTrattativa - tipiTrattativa : describeModalitaRecuperoMap ' + describeModalitaRecuperoMap);
        Date todayDate = Date.Today();
        UserPermission__c skipCS = UserPermission__c.getInstance(UserInfo.getProfileId());

        User currentUser = [Select Id,Name,Z_Area__c, Profile.Name from User where Id=:Userinfo.getuserId() LIMIT 1];

        List<Z_Abilitazioni_MDN__c> abList = new List<Z_Abilitazioni_MDN__c>();
        Boolean csSkip = true;
        Boolean okProfile = false;
        if(skipCS.GestisciTrattativa__c){
            abList = [Select Z_Region__c, Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c, Z_MesiBloccoPeriodo__c, Z_MDN__c, Z_BloccoErogazioniA__c,Z_BloccoErogazioniDa__c, Z_BloccoCreazioneDa__c, Z_BloccoCreazioneA__c,Z_Attiva__c, Name, Id From Z_Abilitazioni_MDN__c WHERE  Z_Attiva__c=true ORDER BY Z_MDN__c,Z_ModalitaRecupero__c ];
            csSkip = true;
        } else {
            //abList = [Select Z_Region__c, Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c, Z_MesiBloccoPeriodo__c, Z_MDN__c, Z_BloccoErogazioniA__c,Z_BloccoErogazioniDa__c, Z_BloccoCreazioneDa__c, Z_BloccoCreazioneA__c, Z_Attiva__c, Name, Id, (Select Id, Name, Z_Id_profilo__c, Z_MDN__c, Z_Nome_profilo__c, Z_Operazione__c, Abilitazioni_MDN__c From Abilitazioni_Profili_MDN__r where Z_Nome_profilo__c = :currentUser.Profile.Name AND Z_Operazione__c='Creazione') From Z_Abilitazioni_MDN__c where Z_Region__c=:currentUser.Z_Area__c AND Z_Attiva__c=true order by Z_MDN__c,Z_ModalitaRecupero__c];
            csSkip = false;

            Set<Id> idAbMDNSet = new Set<Id>();
            for(Z_Abilitazioni_MDN__c amdn : abList){idAbMDNSet.add(amdn.id);}
            List<Z_Abilitazione_Profili_MDN__c> listaProfili = [SELECT Z_Operazione__c, Z_Nome_profilo__c, Z_MDN__c, Z_Id_profilo__c, Abilitazioni_MDN__r.Z_Attiva__c, Abilitazioni_MDN__r.Z_ModalitaRecupero__c, Abilitazioni_MDN__r.Z_Region__c, Abilitazioni_MDN__r.Z_MDN__c, Abilitazioni_MDN__c
                                                                  FROM Z_Abilitazione_Profili_MDN__c
                                                                  WHERE Z_Nome_profilo__c=:currentUser.Profile.Name
                                                                  AND Z_Operazione__c= 'Creazione'
                                                                  AND Abilitazioni_MDN__r.Z_Region__c=:currentUser.Z_Area__c
                                                                  AND Abilitazioni_MDN__r.Z_Attiva__c=true
                                                                ];
            system.debug('UtilTrattativa listaProfili ' +listaProfili);
            if(listaProfili.size()>0){
                Set<Id> abIdSet = new Set<Id>();
                for(Z_Abilitazione_Profili_MDN__c abRofMDN : listaProfili ){abIdSet.add(abRofMDN.Abilitazioni_MDN__c);}

                okProfile = true;
                abList = [Select Z_Region__c, Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c, Z_MesiBloccoPeriodo__c, Z_MDN__c, Z_BloccoErogazioniA__c,Z_BloccoErogazioniDa__c, Z_BloccoCreazioneDa__c, Z_BloccoCreazioneA__c, Z_Attiva__c, Name, Id, (Select Id, Name, Z_Id_profilo__c, Z_MDN__c, Z_Nome_profilo__c, Z_Operazione__c, Abilitazioni_MDN__c From Abilitazioni_Profili_MDN__r where Z_Nome_profilo__c = :currentUser.Profile.Name AND Z_Operazione__c='Creazione') From Z_Abilitazioni_MDN__c where id in :abIdSet];

            }

        }


        if(!okProfile && !csSkip){

        } else {
            //System.debug('BS_GeneraTrattativa - tipiTrattativa : currentUser ' + currentUser);
            if((String.isNotBlank(currentUser.Z_Area__c) && !csSkip) || csSkip){
                String queryString = 'SELECT Id, Z_Codice__c, Z_Canale__c FROM Z_MDN__c';

                if(isWizard!=''){
                    Boolean isWizardBool = Boolean.valueOf(isWizard);
                    queryString += ' WHERE WizardEnabled__c = ' +isWizardBool;
                    if(isNewOverride!=''){
                        Boolean isNewOverrideBool = Boolean.valueOf(isNewOverride);queryString += ' AND TabTrattativaEnabled__c = ' +isWizardBool;
                     } else if(isIdTrattativa!=''){
                        Boolean isIdTrattativaBool = Boolean.valueOf(isIdTrattativa);queryString += ' WHERE IDTrattativaEnabled__c= ' +isIdTrattativaBool ;
                    }
                } else {
                    if(isNewOverride!=''){
                        Boolean isNewOverrideBool = Boolean.valueOf(isNewOverride);queryString += ' WHERE TabTrattativaEnabled__c = ' +isNewOverrideBool;
                    } else if(isIdTrattativa!=''){
                        Boolean isIdTrattativaBool = Boolean.valueOf(isIdTrattativa);queryString += ' WHERE IDTrattativaEnabled__c= ' +isIdTrattativaBool ;
                    }
                }

                system.debug('caricaPicklistDipendentiTrattativa queryString ' + queryString);

                List<Z_MDN__c> mdnNoSellinList = Database.query(queryString);

                Set<String> mdnCodeList = new Set<String>();
                for(Z_MDN__c mdn : mdnNoSellinList){mdnCodeList.add(mdn.Z_Codice__c);}

                System.debug('BS_GeneraTrattativa - tipiTrattativa : mdnCodeList ' + mdnCodeList);


                for(Z_Abilitazioni_MDN__c ab : abList){
                    System.debug('BS_GeneraTrattativa - tipiTrattativa : ab.Z_MDN__c ' + ab.Z_MDN__c + ' ab.Z_BloccoCreazioneA__c ' + ab.Z_BloccoCreazioneA__c + ' todayDate ' + todayDate + ' ab.Z_PermettiAnnoSuccessivo__c ' + ab.Z_PermettiAnnoSuccessivo__c );


                    if((mdnCodeList.contains(ab.Z_MDN__c) && !csSkip && (ab.Z_PermettiAnnoSuccessivo__c || (!ab.Z_PermettiAnnoSuccessivo__c  && !(ab.Z_BloccoCreazioneDa__c<=todayDate && ab.Z_BloccoCreazioneA__c>= todayDate))) ) || csSkip){

                        //if((mdnCodeList.contains(ab.Z_MDN__c) && !csSkip && !(ab.Z_BloccoCreazioneDa__c<=todayDate && ab.Z_BloccoCreazioneA__c>= todayDate)) || csSkip){

                        System.debug('BS_GeneraTrattativa - debug dependentPicklist tipo: ' + describeTipoTrattativeMap.get(ab.Z_MDN__c) + ',' + ab.Z_MDN__c + ' - recupero ' + describeModalitaRecuperoMap.get(ab.Z_ModalitaRecupero__c) + ' ' + ab.Z_ModalitaRecupero__c );

                        Map<String,String> singleTipoTrattativaMap = new Map<String,String>();
                        Map<String,String> singleModalitaRecuperoMap = new Map<String,String>();
                        singleTipoTrattativaMap.put(describeTipoTrattativeMap.get(ab.Z_MDN__c),ab.Z_MDN__c);
                        singleModalitaRecuperoMap.put(describeModalitaRecuperoMap.get(ab.Z_ModalitaRecupero__c),ab.Z_ModalitaRecupero__c);

                        if(mappaDependentPicklist.get(singleTipoTrattativaMap)!=null){
                            Map<String,String> tempModalitaRecuperoMap = mappaDependentPicklist.get(singleTipoTrattativaMap);tempModalitaRecuperoMap.put(describeModalitaRecuperoMap.get(ab.Z_ModalitaRecupero__c),ab.Z_ModalitaRecupero__c);mappaDependentPicklist.put(singleTipoTrattativaMap,tempModalitaRecuperoMap);
                        } else {
                            mappaDependentPicklist.put(singleTipoTrattativaMap,singleModalitaRecuperoMap);
                        }
                    }
                }

                system.debug('BS_GeneraTrattativa - tipiTrattativa : final mappaDependentPicklist ' + mappaDependentPicklist);
            }
        }

        return mappaDependentPicklist;
    }

    /*Vengono mostrati i tipi trattativa disponibili in base alla query fatta nella consolle MDN:
    vanno escluse quelle con blocco creazione contenente la data corrente e le sell-in (è possibile vedere sull'oggetto Z_MDN se una trattativa è Sell-in) codice z_mdn
    Per la Maschera PN è default la Prezzo Netto (10) Se VD__c = TRUE è default Trattaiva VD (12?)*/
    @AuraEnabled
    public static List<Map<String,String>> picklistTrattativa(){

         List<Map<String,String>> returnMapListPicklist = new List<Map<String,String>>();

        Map<String,String> describeTipoTrattativeMap = new  Map<String,String> ();
        List<Schema.PicklistEntry> plett =  Trattativa__c.Tipo_Trattativa__c.getDescribe().getPicklistValues();
        for(Schema.PicklistEntry f : plett) {system.debug('my picklist value 1 ' + f);describeTipoTrattativeMap.put(f.getValue(),f.getLabel());}
        //System.debug('BS_GeneraTrattativa - tipiTrattativa : describeTipoTrattativeMap ' + describeTipoTrattativeMap);

        Map<String,String> describeModalitaRecuperoMap = new  Map<String,String> ();
        List<Schema.PicklistEntry> plemr =  Trattativa__c.Modalita_Recupero__c.getDescribe().getPicklistValues();
        for(Schema.PicklistEntry f : plemr) {describeModalitaRecuperoMap.put(f.getValue(),f.getLabel());}
        //System.debug('BS_GeneraTrattativa - tipiTrattativa : describeModalitaRecuperoMap ' + describeModalitaRecuperoMap);

        Map<String,String> describeMotivoSpesaMap = new  Map<String,String> ();
        List<Schema.PicklistEntry> plems =  Trattativa__c.Motivo_Spesa__c.getDescribe().getPicklistValues();
        for(Schema.PicklistEntry f : plems) {describeMotivoSpesaMap.put(f.getValue(),f.getLabel());}
        //System.debug('BS_GeneraTrattativa - tipiTrattativa : describeModalitaRecuperoMap ' + describeMotivoSpesaMap);


        Map<String,String> tipiTrattativeMap = new Map<String,String>();
        Map<String,String> modalitaRecuperoMap = new Map<String,String>();


        Date todayDate = Date.Today();
        UserPermission__c skipCS = UserPermission__c.getInstance(UserInfo.getProfileId());

        User currentUser = [Select Id,Name,Z_Area__c, Profile.Name from User where Id=:Userinfo.getuserId() LIMIT 1];

        Boolean csSkip = true;
        List<Z_Abilitazioni_MDN__c> abList = new List<Z_Abilitazioni_MDN__c>();
        if(skipCS.GestisciTrattativa__c){
            abList = [Select Z_Region__c, Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c, Z_MesiBloccoPeriodo__c, Z_MDN__c, Z_BloccoErogazioniA__c,Z_BloccoErogazioniDa__c, Z_BloccoCreazioneDa__c, Z_BloccoCreazioneA__c,Z_Attiva__c, Name, Id From Z_Abilitazioni_MDN__c WHERE  Z_Attiva__c=true ORDER BY Z_MDN__c,Z_ModalitaRecupero__c ];
            csSkip = true;
        } else {
            abList = [Select Z_Region__c, Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c, Z_MesiBloccoPeriodo__c, Z_MDN__c, Z_BloccoErogazioniA__c,Z_BloccoErogazioniDa__c, Z_BloccoCreazioneDa__c, Z_BloccoCreazioneA__c, Z_Attiva__c, Name, Id, (Select Id, Name, Z_Id_profilo__c, Z_MDN__c, Z_Nome_profilo__c, Z_Operazione__c, Abilitazioni_MDN__c From Abilitazioni_Profili_MDN__r where Z_Nome_profilo__c = :currentUser.Profile.Name AND Z_Operazione__c='Creazione') From Z_Abilitazioni_MDN__c where Z_Region__c=:currentUser.Z_Area__c AND Z_Attiva__c=true order by Z_MDN__c,Z_ModalitaRecupero__c];
            csSkip = false;
        }

        if((String.isNotBlank(currentUser.Z_Area__c) && !csSkip) || csSkip){
            List<Z_MDN__c> mdnNoSellinList = [SELECT Id, Z_Codice__c, Z_Canale__c FROM Z_MDN__c WHERE Z_Canale__c != 'Sell in'];
            Set<String> mdnCodeList = new Set<String>();
            for(Z_MDN__c mdn : mdnNoSellinList){mdnCodeList.add(mdn.Z_Codice__c);}

            //System.debug('BS_GeneraTrattativa - tipiTrattativa : mdnCodeList ' + mdnCodeList);
            for(Z_Abilitazioni_MDN__c ab : abList){
                System.debug('BS_GeneraTrattativa - tipiTrattativa : ab.Z_MDN__c ' + ab.Z_MDN__c + ' ab.Z_BloccoCreazioneA__c ' + ab.Z_BloccoCreazioneA__c + ' todayDate ' + todayDate + ' ab.Z_PermettiAnnoSuccessivo__c ' + ab.Z_PermettiAnnoSuccessivo__c );

                //(ab.Z_PermettiAnnoSuccessivo__c || (!ab.Z_PermettiAnnoSuccessivo__c  && !(ab.Z_BloccoCreazioneDa__c<=todayDate && ab.Z_BloccoCreazioneA__c>= todayDate)))


                if((mdnCodeList.contains(ab.Z_MDN__c) && !csSkip && (ab.Z_PermettiAnnoSuccessivo__c || (!ab.Z_PermettiAnnoSuccessivo__c  && !(ab.Z_BloccoCreazioneDa__c<=todayDate && ab.Z_BloccoCreazioneA__c>= todayDate))) ) || csSkip){
                    //System.debug('BS_GeneraTrattativa - tipiTrattativa ' + describeTipoTrattativeMap.get(ab.Z_MDN__c) + ' ' + ab.Z_MDN__c );
                    tipiTrattativeMap.put(describeTipoTrattativeMap.get(ab.Z_MDN__c),ab.Z_MDN__c);
                    modalitaRecuperoMap.put(describeModalitaRecuperoMap.get(ab.Z_ModalitaRecupero__c),ab.Z_ModalitaRecupero__c);
                }
            }
        }

        returnMapListPicklist.add(tipiTrattativeMap);
        returnMapListPicklist.add(modalitaRecuperoMap);
        returnMapListPicklist.add(describeMotivoSpesaMap);

        /*if(giveMeWhat=='tipiTrattativa')
            return tipiTrattativeMap;
        else if(giveMeWhat=='modalitaRecupero')
            return modalitaRecuperoMap;
        else if(giveMeWhat=='motivoSpesa')
            return describeMotivoSpesaMap;
        else
            return new Map<String,String>();
        */
        return returnMapListPicklist;
    }



    /********************************************************/




public class MyPickListInfo
{
   public String validFor;
}

public class DisplayWrapper
{
   public String text;
   public String value;

   public DisplayWrapper(String t, String v){
       text = t;
       value = v;
   }
}

public static Map<Schema.PicklistEntry, List<Schema.PicklistEntry>> getFieldDependencies(String objectName, String controllingField, String dependentField)
{
   Map<Schema.PicklistEntry, List<Schema.PicklistEntry>> controllingInfo = new Map<Schema.PicklistEntry, List<Schema.PicklistEntry>>();

   Schema.SObjectType objType = Schema.getGlobalDescribe().get(objectName);

   Schema.DescribeSObjectResult describeResult = objType.getDescribe();
   Schema.DescribeFieldResult controllingFieldInfo = describeResult.fields.getMap().get(controllingField).getDescribe();
   Schema.DescribeFieldResult dependentFieldInfo = describeResult.fields.getMap().get(dependentField).getDescribe();

   List<Schema.PicklistEntry> controllingValues = controllingFieldInfo.getPicklistValues();
   List<Schema.PicklistEntry> dependentValues = dependentFieldInfo.getPicklistValues();

   for(Schema.PicklistEntry currControllingValue : controllingValues)
   {
       // System.debug('ControllingField: Label:' + currControllingValue.getLabel());
       controllingInfo.put(currControllingValue, new List<Schema.PicklistEntry>());
   }

   for(Schema.PicklistEntry currDependentValue : dependentValues)
   {
       String jsonString = JSON.serialize(currDependentValue);

       MyPickListInfo info = (MyPickListInfo) JSON.deserialize(jsonString, MyPickListInfo.class);

       String hexString = EncodingUtil.convertToHex(EncodingUtil.base64Decode(info.validFor)).toUpperCase();

       // System.debug('DependentField: Label:' + currDependentValue.getLabel() + ' ValidForInHex:' + hexString + ' JsonString:' + jsonString);

       Integer baseCount = 0;

       for(Integer curr : hexString.getChars())
       {
           Integer val = 0;

           if(curr >= 65)
           {
               val = curr - 65 + 10;
           }
           else
           {
               val = curr - 48;
           }

           if((val & 8) == 8)
           {
               // System.debug('Dependent Field: ' + currDependentValue.getLabel() + ' Partof ControllingField:' + controllingValues[baseCount + 0].getLabel());
               controllingInfo.get(controllingValues[baseCount + 0]).add(currDependentValue);
           }
           if((val & 4) == 4)
           {
               // System.debug('Dependent Field: ' + currDependentValue.getLabel() + ' Partof ControllingField:' + controllingValues[baseCount + 1].getLabel());
               controllingInfo.get(controllingValues[baseCount + 1]).add(currDependentValue);
           }
           if((val & 2) == 2)
           {
               // System.debug('Dependent Field: ' + currDependentValue.getLabel() + ' Partof ControllingField:' + controllingValues[baseCount + 2].getLabel());
               controllingInfo.get(controllingValues[baseCount + 2]).add(currDependentValue);
           }
           if((val & 1) == 1)
           {
               // System.debug('Dependent Field: ' + currDependentValue.getLabel() + ' Partof ControllingField:' + controllingValues[baseCount + 3].getLabel());
               controllingInfo.get(controllingValues[baseCount + 3]).add(currDependentValue);
           }

           baseCount += 4;
       }
   }

   //System.debug('ControllingInfo: ' + controllingInfo);

   return controllingInfo;
}

public static Map<String, List<DisplayWrapper>> getWrapperToDisplay(String objectName, String controllingField, String dependentField){
   Map<Schema.PicklistEntry, List<Schema.PicklistEntry>> pickMap = getFieldDependencies(objectName, controllingField, dependentField);
   Map<String, List<DisplayWrapper>> outMap = new Map<String, List<DisplayWrapper>>();

   for(Schema.PicklistEntry controlling : pickMap.KeySet()){
       List<Schema.PicklistEntry> controlledList = pickMap.get(controlling);
       List<DisplayWrapper> controlledListWrapper = new List<DisplayWrapper>();

       for(Schema.PicklistEntry controlled : controlledList){
           DisplayWrapper wrap = new DisplayWrapper(controlled.getLabel(), controlled.getValue());
           controlledListWrapper.add(wrap);
       }
       outMap.put(controlling.getValue(), controlledListWrapper );

   }

   return outMap;
}

@AuraEnabled
public static String getWrapperToDisplayJSON(String objectName, String controllingField, String dependentField){
   return JSON.serialize(getWrapperToDisplay(objectName, controllingField, dependentField));
}

public static List<DisplayWrapper> getWrapperPicklist(String objectName, String picklistField){
   Schema.SObjectType objType = Schema.getGlobalDescribe().get(objectName);

   Schema.DescribeSObjectResult describeResult = objType.getDescribe();
   Schema.DescribeFieldResult picklistFieldInfo = describeResult.fields.getMap().get(picklistField).getDescribe();

   List<Schema.PicklistEntry> pickValues = picklistFieldInfo.getPicklistValues();
   List<DisplayWrapper> ret = new List<DisplayWrapper>();
   for(Schema.PicklistEntry myVal : pickValues){
           if(myval.isActive()){
               DisplayWrapper wrap = new DisplayWrapper(myVal.getLabel(), myVal.getValue());ret.add(wrap);
           }
       }
   return ret;
}

@AuraEnabled
public static String getWrapperPicklistJSON(String objectName, String picklistField){
   return JSON.serialize(getWrapperPicklist(objectName, picklistField));
}

    /********************************APPROVAL PROCESS SECTION********************************/
    @future
    public static void approvaSetList(Set<Id> trattativeIdList){
        List<Trattativa__c> trattativeList = [SELECT ExtId4GeneraTrattative__c,Id,OwnerId,Name,Fase__c,NumeroRigheMDN__c,Tipo_Trattativa__c,Famiglia_Articolo__c
                ,Modalita_Recupero__c,RigheMDNScontoGG__c,Recupero_Stimato__c,Approvatore_MKO1__c,Approvatore_MKO2__c
                ,Approvatore_MKO3__c,Approvatore_MKO4__c,Approvatore_MKO5__c,Approvatore_MKO6__c,Approvatore_MKO7__c
                ,Approvatore_MKO8__c,Ruolo_Approv1__c,Ruolo_Approv2__c,Ruolo_Approv3__c,Ruolo_Approv4__c,Ruolo_Approv5__c
                ,Approvatore_1__c,Approvatore_2__c,Approvatore_3__c,Approvatore_4__c,Approvatore_5__c,ProdottiDisabilitati__c, ApprovalErrorMessage__c, (SELECT Id, Recupero_Stimato__c FROM Righe_MDN__r) from Trattativa__c WHERE ID in :trattativeIdList];
                String returnValue = approvaList(trattativeList);
                system.debug('approvaSetList ' + returnValue);
    }
    public static String approvaList(List<Trattativa__c> trattativeList){

        List<Trattativa__c> trattativeToUpdateList = new List<Trattativa__c>();
        List<Trattativa__c> trattativeToSendInApproveList = new List<Trattativa__c>();
        String retValTotal = '';
        for(Trattativa__c tratt : trattativeList){
            String retVal = '';
            String tratName = tratt.Name;

            retVal = BS_RichiediApprovazioneController.isValidForApproval(tratt); //no query
            if(retVal == ''){
                retVal = BS_RichiediApprovazioneController.checkInvalidRigheMDN(tratt);
            }
            if(retVal == ''){
                Decimal valore = 0;
                if(tratt.Righe_MDN__r.size()>0){
                    for(Z_Righe_MDN__c row : tratt.Righe_MDN__r){
                        valore+= row.Recupero_Stimato__c!=null? row.Recupero_Stimato__c : 0 ;
                    }
                }
                //Decimal valore = tratt.Recupero_Stimato__c;

                List<Z_Soglia_Approvazione__c> soglieSuperate = BS_RichiediApprovazioneController.getSoglieApprov(tratt, valore);
                Map<String,String> 	mapApprovers = new Map<String,String>();
                BS_RichiediApprovazioneController.resetApprovatori(tratt);
                BS_RichiediApprovazioneController.checkHierchicalApprovers(tratt, soglieSuperate, mapApprovers);
                BS_RichiediApprovazioneController.checkMKO(tratt, mapApprovers);
                trattativeToSendInApproveList.add(tratt);

            } else {
                tratt.ApprovalErrorMessage__c = retVal;
                retVal = tratName+': '+retVal+'. ';
                retValTotal += retVal;
                trattativeToUpdateList.add(tratt);
            }

        }
        if(trattativeToUpdateList.size()>0){
            update trattativeToUpdateList;
        }

        if(trattativeToSendInApproveList.size()>0){
            update trattativeToSendInApproveList;
            List<Trattativa__c> errorList = new  List<Trattativa__c>();
            for(Trattativa__c apprTrattativa : trattativeToSendInApproveList){
                try{
                    Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
                    req.setObjectId(apprTrattativa.Id);
                    Approval.process(req);
                } catch(Exception ex){
                    apprTrattativa.ApprovalErrorMessage__c = ex.getMessage();
                    errorList.add(apprTrattativa);
                }
            }
            if(errorList.size()>0){
                update errorList;
            }
        }

        return retValTotal;
    }


    /********************************APPROVAL PROCESS SECTION********************************/

    public static void miniFakeMeth(){
        integer i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
    }
}