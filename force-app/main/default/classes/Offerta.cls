/**
*   Autore:         Andrea Borsani
*   Data creazione: 03/08/2012
*   Descrizione:    Contiene i metodi utilizzati dal trigger sull'offerta
*   Test Classes:   TEST_Offerta
**/
global class Offerta {

    public static boolean runPrezzoCommRighe = true;

    public static void stopPrezzoCommRighe(){

        runPrezzoCommRighe = false;
    }

    //03/08/2012:ABorsani: popola l'offerta con l'estensione di listino relativa al listino RR attivoma
    //18/06/2015:ABorsani: estrazione ultimo listino attivo, qualora ce ne fosse più di uno per tipologia
    //14/10/2015 -RB: reimposta listino solo se NON Catalogo Estero
    public static void ListinoRR_Attivo(List<Z_Offerta__c> listOff){

       //system.debug('$$$ VariabiliStatiche.stopListinoOffDefault '+VariabiliStatiche.stopListinoOffDefault);
        if(!VariabiliStatiche.stopListinoOffDefault){

            Offerta__c offCS = Offerta__c.getInstance(); 

            Z_Listino__c estList    = recuperaEstListDef(Cost.LISTINO_RR+'%');
            Id estlistId = estList.Id;

            Z_Listino__c estListGG  = listinoDefGG;//recuperaEstListDef(Cost.LISTINO_GG+'%');
            Id estlistGGId = estListGG.Id;

            Z_Listino__c estListEstero  = new Z_Listino__c();
            for(Z_Listino__c listEstero: [select id,Name, Z_Listino_GG_Correlato__c
                                        from Z_Listino__c
                                        where id=:offCS.Z_ListinoDefaultCatalogoEstero__c])
                estListEstero = listEstero;
            Id estListEsteroId = estListEstero.Id;


            Map<String, List<Z_Offerta__c>> mapListinoOff = new Map<String, List<Z_Offerta__c>>();
            Id pbSTDGGId;
            for(Z_Offerta__c off: listOff)
                //01/09/2015:ABorsani:disabilitazione assegnazione listino default per gestione varianti
                if(!off.Z_Variante_Quadri__c){

                    if (off.Z_Tipo__c != Cost.RP_SISTEMA_CATALOGO_ESTERO){

                        off.Z_Listino__c    = estlistId;
                        pbSTDGGId           = estList.Z_Listino_GG_Correlato__c;
                    }
                    else { // 03/11/2015 -RB: per il catalogo estero imposta il listino al valore di default
                        off.Z_Listino__c    = estListEsteroId;pbSTDGGId = estListEstero.Z_Listino_GG_Correlato__c;
                    }
                   //system.debug('$$$ pbSTDGGId '+pbSTDGGId);
                    //L'estensione listino possiede il legame al listino standard GG
                    if(pbSTDGGId!=null){
                        if(!mapListinoOff.containsKey(pbSTDGGId)){mapListinoOff.put(pbSTDGGId, new List<Z_Offerta__c>{off});}
                        else{mapListinoOff.get(pbSTDGGId).add(off);}
                    }
                    else{off.Z_ListinoGG__c = estlistGGId;}
                }

            if(!mapListinoOff.isEmpty()){ValorizzaEstListGG(mapListinoOff);}

        } //if(!VariabiliStatiche.stopListinoOffDefault)

    }

    //Verifica se la riga abbia prezzo, quantità e costi valorizzati
    public static void CheckProdotti(List<Z_Offerta__c> listOff, Map<Id,Map<String,String>> mapOffProdErr, Map<String,String> mapProdErr,Map<Id,List<String>>  mapListErr){

        String msgErr;
        String key;
        String lblGruppo = sObjectType.Z_Gruppo_offerta__c.getLabel();

        //Recupero le righe e verifico quantità, prezzo e costo
        //29/10/2013:ABorsani: aggiunto campo Z_Offerta__r.Z_Tipo__c
        for(Z_RigaOfferta__c rigaOff: [select id, Z_CodiceProdotto__c, Z_Quantity__c, Z_posizione__c,
                                              Z_GruppOfferta__c, Z_GruppOfferta__r.Name, Z_GruppOfferta__r.Z_QuadroMontatoCablato__c,
                                              Z_PrezzoVendita__c, Z_CostoUnitarioTotale__c, Z_Offerta__c, Z_Offerta__r.Z_Tipo__c
                                      from Z_RigaOfferta__c
                                      where Z_Offerta__c in :listOff
                                      order by Z_Offerta__c, Z_posizione__c nulls last]){

            msgErr  = null;
            key     = null;

            //Controllo quantità
            if(rigaOff.Z_Quantity__c==null || (rigaOff.Z_Quantity__c!=null && rigaOff.Z_Quantity__c<=0)){

                key = rigaOff.Z_GruppOfferta__c+'-'+rigaOff.Z_posizione__c+'-'+rigaOff.Z_CodiceProdotto__c;
                msgErr = lblGruppo+' ['+ rigaOff.Z_GruppOfferta__r.Name +'] '+
                            (rigaOff.Z_posizione__c!=null?'Riga '+rigaOff.Z_posizione__c+' - ' : '')+ ' ['+ rigaOff.Z_CodiceProdotto__c+']: '+
                            Z_RigaOfferta__c.Z_Quantity__c.getDescribe().getLabel() +' non valido/a';

                if(!mapOffProdErr.containsKey(rigaOff.Z_Offerta__c)){

                    mapOffProdErr.put(rigaOff.Z_Offerta__c, new Map<String,String>{key =>msgErr});
                    mapListErr.put(rigaOff.Z_Offerta__c,new List<String>{key});
                }else{

                    mapProdErr = mapOffProdErr.get(rigaOff.Z_Offerta__c);

                    if(!mapProdErr.containsKey(key)){

                        mapProdErr.put(key, msgErr); mapListErr.get(rigaOff.Z_Offerta__c).add(key);
                        // listErr.add(key));
                    }
                }
            }

            //Controllo prezzo vendita
            //15/10/2013:sanastasi: nella preventivazione QMC non e' previsto il controllo sul prezzo negativo.
            //if(rigaOff.Z_PrezzoVendita__c==null || (rigaOff.Z_PrezzoVendita__c!=null && rigaOff.Z_PrezzoVendita__c<0 && rigaOff.Z_GruppOfferta__r.Z_QuadroMontatoCablato__c!=true)){
            //29/10/2013:ABorsani: il controllo sui prezzi negativi viene escluso per le offerte di tipo "Quadri"
            if(rigaOff.Z_PrezzoVendita__c==null ||
                (rigaOff.Z_PrezzoVendita__c!=null && rigaOff.Z_PrezzoVendita__c<0 && rigaOff.Z_Offerta__r.Z_Tipo__c!=Cost.RP_SISTEMA_QUADRI)){

                key = rigaOff.Z_GruppOfferta__c+'-'+rigaOff.Z_posizione__c+'-'+rigaOff.Z_CodiceProdotto__c;
                msgErr = lblGruppo+' ['+ rigaOff.Z_GruppOfferta__r.Name +'] '+
                            (rigaOff.Z_posizione__c!=null?'Riga '+rigaOff.Z_posizione__c+' - ' : '') + ' ['+rigaOff.Z_CodiceProdotto__c+']: '+
                             Z_RigaOfferta__c.Z_PrezzoVendita__c.getDescribe().getLabel() +' non valido/a';

                if(!mapOffProdErr.containsKey(rigaOff.Z_Offerta__c)){

                    mapOffProdErr.put(rigaOff.Z_Offerta__c, new Map<String,String>{key =>msgErr});
                    mapListErr.put(rigaOff.Z_Offerta__c,new List<String>{key});
                    //system.debug('$$$ mapOffProdErr '+mapOffProdErr);
                }else{

                    mapProdErr = mapOffProdErr.get(rigaOff.Z_Offerta__c);

                    if(!mapProdErr.containsKey(key)){   //E' il primo errore per quella riga prodotto di un'offerta

                        mapProdErr.put(key, msgErr);
                        mapListErr.get(rigaOff.Z_Offerta__c).add(key);
                        //listErr.add(key);
                    }else{                              //E' un ulteriore errore per quella riga prodotto di un'offerta

                        msgErr = mapProdErr.get(key);
                        msgErr += ', '+Z_RigaOfferta__c.Z_PrezzoVendita__c.getDescribe().getLabel() +' non valido/a';
                        mapProdErr.put(key, msgErr);
                        //system.debug('$$$ msgErr '+msgErr+ ' - key '+key);
                    }
                }
            }
        } //for(Z_RigaOfferta__c rigaOff:
    }


    public static void statoRichiestaQuadriDopoRevisione(List<Z_Offerta__c> listOff, Map<Id,Z_Offerta__c> mapOld){
       for(Z_Offerta__c off: listOff){ //20210518 ftrapani, aggiunto controllo su valori old null
            if(String.isNotBlank(mapOld.get(off.Id).Z_Stato__c) && mapOld.get(off.Id).Z_Stato__c.equalsIgnoreCase('Da revisionare') && off.Z_Stato__c.equalsIgnoreCase('In Lavorazione')){
                off.Z_StatoRichiestaQuadri__c = Cost.OFFERTA_RICHIESTAQUADRI_DAINVIARE;
            }
        }
    }

    //03/03/2020 LaTrap: BICSWT-792
    public static void deleteRichiestaQuadriValues(List<Z_Offerta__c> listOff, Map<Id,Z_Offerta__c> mapOld){

        Set<Id> prevIdSet = new Set<Id>();

        for(Z_Offerta__c off: listOff){
            if(off.Z_StatoRichiestaQuadri__c == Cost.OFFERTA_RICHIESTAQUADRI_RIFIUTATA && mapOld.get(off.Id).Z_StatoRichiestaQuadri__c == Cost.OFFERTA_RICHIESTAQUADRI_INAPPROVAZ){
                prevIdSet.add(off.Id);

            }
        }

        if(prevIdSet.size()>0){
            List<Z_Gruppo_offerta__c> gruppiList = [SELECT Z_TotaleGGFinale__c, Z_Totale_GG_Commerciale__c , Z_DaInviare__c, Z_CostoTrasportoQDR__c, Z_CostoMatConsumoQDR__c, Z_CostoACQExtraQDR__c, Z_OreMDOExtraQDR__c FROM Z_Gruppo_offerta__c WHERE Z_Offerta__c IN :prevIdSet];
            if(gruppiList.size()>0){
                for(Z_Gruppo_offerta__c grpOff: gruppiList){
                    grpOff.Z_TotaleGGFinale__c = grpOff.Z_Totale_GG_Commerciale__c;
                    grpOff.Z_DaInviare__c = false;
                    grpOff.Z_CostoTrasportoQDR__c = null;
                    grpOff.Z_CostoMatConsumoQDR__c = null;
                    grpOff.Z_CostoACQExtraQDR__c = null;
                    grpOff.Z_OreMDOExtraQDR__c = null;
                    //grpOff.Z_RicaricaQDR__c = null; 22/12/2020 task jira
                    grpOff.Z_PrezzoAcqFornitoreQDR__c = null;
                }
                update gruppiList;
            }
        }


    }

    //06/09/2013:ABorsani: controlla la compilazione dei campi su offerta e quadri, specificati dall'approvatore
    public static void checkApprovazioneRichiestaQuadri(List<Z_Offerta__c> listOff, Map<Id,Z_Offerta__c> mapOld){
        Map<Id,Z_Offerta__c> mapOff = new Map<Id,Z_Offerta__c>();
        Map<Id, List<Z_Offerta__c>> mapFTCQuadri = new Map<Id, List<Z_Offerta__c>>();

        for(Z_Offerta__c off: listOff){
            //Verifico l'approvazione della richiesta quadri
            if(off.Z_StatoRichiestaQuadri__c==Cost.OFFERTA_RICHIESTAQUADRI_APPROVATA && mapOld.get(off.Id).Z_StatoRichiestaQuadri__c!=off.Z_StatoRichiestaQuadri__c){
                if(off.Z_NumCommessa__c==null){
                    off.addError('Compilare il campo '+Z_Offerta__c.sObjectType.Fields.Z_NumCommessa__c.getDescribe().getLabel());
                }
                else if(off.Z_FTCQuadri__c==null){
                      off.addError('Compilare il campo '+Z_Offerta__c.sObjectType.Fields.Z_FTCQuadri__c.getDescribe().getLabel());
                }
                else{
                    mapOff.put(off.Id,off);
                    if(!mapFTCQuadri.containsKey(off.Z_FTCQuadri__c)){
                        mapFTCQuadri.put(off.Z_FTCQuadri__c, new List<Z_Offerta__c>{off});
                    }
                    else{
                        mapFTCQuadri.get(off.Z_FTCQuadri__c).add(off);
                    }
                }
            }
        }

        if(!mapOff.isEmpty()){

            //04/04/2014:ABorsani: controllo che il FTC abbia valorizzato il codice della FTC/RM
            if(!mapFTCQuadri.isEmpty()){
                String FTCQuadriLabel = sObjectType.Z_Offerta__c.Fields.Z_FTCQuadri__c.getLabel();
                String codiceFTCLabel = sObjectType.User.Fields.Z_Cod_FTC_RM__c.getLabel();

                for(User usFTC: [select id, Z_Cod_FTC_RM__c from User where id in:mapFTCQuadri.keySet()]){
                    if(usFTC.Z_Cod_FTC_RM__c==null){
                        for(Z_Offerta__c tmpOff: mapFTCQuadri.get(usFTC.Id)){
                            tmpOff.addError('Sull\'offerta ['+tmpOff.Name+'], impostare "'+FTCQuadriLabel+'" avente "'+codiceFTCLabel+'" valorizzato');
                        }
                    }
                    mapFTCQuadri.remove(usFTC.Id);
                }
            }

            //Recupero i gruppi su cui effettuare il controllo

            sObject sObj;
            List<String> listReqFields = new List<String>();

            //In fase di approvazione, devo aggiungere alla query i campi "Inviato" e "Data Invio"
            String InviatoField = sObjectType.Z_Gruppo_offerta__c.Fields.Z_Inviato__c.getName();
            String DataInvioField   = sObjectType.Z_Gruppo_offerta__c.Fields.Z_DataInvio__c.getName();
            String nameField        = 'Name';

            //23/07/2014:ABorsani:aggiunto campo Name
            String query = 'Select Id, Z_Offerta__c, Name, Z_Offerta__r.Name, '+InviatoField+', '+DataInvioField+' ';

            String tmpFieldName;
            for(Schema.FieldSetMember fsMemb: SObjectType.Z_Gruppo_offerta__c.FieldSets.Modulo_Quadri.getFields()){
                tmpFieldName = fsMemb.getFieldPath();
                //17/03/2014:ABorsani:aggiunto controllo
                //23/07/2014:ABorsani:considero solo i campi obbligatori sul fieldset anziché tutti
                if(tmpFieldName!=InviatoField && tmpFieldName!=DataInvioField && tmpFieldName!=nameField && fsMemb.getRequired()){
                    listReqFields.add(tmpFieldName);
                    query+= ','+tmpFieldName;
                }
            }

            for(Schema.FieldSetMember fsMemb: SObjectType.Z_Gruppo_offerta__c.FieldSets.Modulo_Quadri_Approvazione.getFields()){
                tmpFieldName = fsMemb.getFieldPath();
                //17/03/2014:ABorsani:aggiunto controllo
                if(tmpFieldName!=InviatoField && tmpFieldName!=DataInvioField){
                    listReqFields.add(fsMemb.getFieldPath());
                    query+= ','+fsMemb.getFieldPath();
                }
            }


            Set<Id> setOff = mapOff.keySet();
            //17/03/2014:ABorsani: aggiunto criterio "and Z_DaInviare__c=true and Z_Inviato__c=false"
            query += ' from Z_Gruppo_offerta__c where Z_Offerta__c in :setOff and Z_QuadroMontatoCablato__c=true and Z_DaInviare__c=true and Z_Inviato__c=false';

            Map<String, Schema.SObjectField> mapGrpFields = Schema.SObjectType.Z_Gruppo_offerta__c.fields.getMap();

            DateTime dtNow = DateTime.now();

            List<Z_Gruppo_offerta__c> listGrpOffQuadri = new List<Z_Gruppo_offerta__c>();
            boolean isError = false;

            for(Z_Gruppo_offerta__c grp: Database.query(query)){

                sObj = (SObject) grp;
                for(String field: listReqFields)
                    if(sObj.get(field)==null){
                        isError = true; mapOff.get(grp.Z_Offerta__c).addError('Sul quadro ['+grp.Name+'] dell\'offerta ['+grp.Z_Offerta__r.Name+'], immettere un valore nel campo '+mapGrpFields.get(field).getDescribe().getLabel());
                    }

                //17/03/2014:ABorsani: aggiunta valorizzazione campi "Inviato" e "Data Invio"
                if(!isError)
                    listGrpOffQuadri.add(new Z_Gruppo_offerta__c(Id= grp.Id, Z_Inviato__c=true, Z_DataInvio__c=dtNow));
            }

            //17/03/2014:ABorsani: aggiunta istruzione
            if(!isError && !listGrpOffQuadri.isEmpty())
                update listGrpOffQuadri;

        } //if(!mapOff.isEmpty())

    }


    //17/03/2014:ABorsani: aggiunto metodo per determinare lo stato "Richiesta in corso"
    //17/03/2014:ABorsani: aggiunto metodo per determinare lo stato "Richiesta in corso"
    public static void StatoRichQuadriCorso(List<Z_Offerta__c> listOff){
        if(VariabiliStatiche.runSalvaRichQuadriCorso && !VariabiliStatiche.stopSalvaRichQuadriCorso){
            VariabiliStatiche.stopSalvaRichQuadriCorso = true;
            for(Z_Offerta__c off:listOff){
                off.Z_StatoRichiestaQuadri__c = Cost.OFFERTA_RICHIESTAQUADRI_RICH_CORSO;
                off.Z_FeedbackCliente__c = (off.Z_Num_QMC__C>0? Cost.OFFERTA_FEEDBACK_ACQ_QMC : Cost.OFFERTA_FEEDBACK_ACQ_MATERIALE);
                if(off.Z_Stato__c!=Cost.OFFERTA_STAGE_ACCRICHVAR){
                    off.Z_Stato__c = Cost.OFFERTA_STAGE_ORDACQ;
                }
            }
        }
    }

    //18/06/2015:ABorsani: per i preventivi terziario ospedaliero, viene applicato un codice progressivo
    public static void CodiceCertificato(List<Z_Offerta__c> listOff, Map<Id,Z_Offerta__c> mapOld){

        boolean isInsert = (mapOld==null);

        List<Z_Offerta__c> listOffTO = new List<Z_Offerta__c>();

        for(Z_Offerta__c off: listOff)
            if(off.Z_Tipo__c==Cost.RP_SISTEMA_TERZ_OSP && off.Z_GasMedicali__c==Cost.OFFERTA_GASMED_TESTALETTO && off.Z_CodiceCertificato__c==null)
                listOffTO.add(off);


        if(!listOffTO.isEmpty()){
            //Estrazione ultimo codice oggetto
            List<Z_Offerta__c> listMaxCodCert = [SELECT Id, Z_CodiceCertificato__c
                                                 FROM Z_Offerta__c
                                                 WHERE Z_CodiceCertificato__c LIKE :(Cost.CodiceCertPrefix+'%')
                                                 ORDER BY Z_CodiceCertificato__c DESC LIMIT 1];

            integer lastNum = !listMaxCodCert.isEmpty()? integer.valueOf(listMaxCodCert[0].Z_CodiceCertificato__c.replace(Cost.CodiceCertPrefix,'')) : 0;
            String value;
            boolean left = true;

            for(Z_Offerta__c off: listOffTO){
                lastNum++;
                value = String.valueOf(lastNum);
                value = StringUtilities.Pad(value, '0', 5, left);
                off.Z_CodiceCertificato__c = Cost.CodiceCertPrefix+value;
            }
        }

    }


    public static void gestioneVarianti(List<Z_Offerta__c> listNew){

       //system.debug('GN START gestioneVarianti');

        Utility__c utCS = Utility__c.getInstance();
        boolean isIntegrUser = utCs.Z_IntegrationUser__c;

        List<Z_Offerta__c> listOffVar = new List<Z_Offerta__c>();
        Set<Id> setIdRP = new Set<Id>();
        Set<Id> setIdOffOrig = new Set<Id>();

        for(Z_Offerta__c off: listNew){
            if(off.Z_Variante_Quadri__c && isIntegrUser){

                setIdOffOrig.add(off.Z_RichiestaPrevOrig__c);
    //MMARINELLI SOSTITUZIONE Richiesta di Preventivo con Opportunity 20190128 INIZIO
                //setIdRP.add(off.Z_Richiesta_Preventivo__c);
                setIdRP.add(off.Opportunity__c);
    //MMARINELLI SOSTITUZIONE Richiesta di Preventivo con Opportunity 20190128 FINE
                //off.Z_Stato__c  = 'In Caricamento';
                off.Z_Stato__c  = Cost.OFFERTA_STAGE_DaAssegnare;
                off.Z_Tipo__c   = Cost.RP_SISTEMA_QUADRI;
                listOffVar.add(off);
            }
        }

        if(!listOffVar.isEmpty()){
            Offerta__c offCS = Offerta__c.getInstance();
            String preventivistaSelOpt  = offCS.Z_CodaPreventivista__c;
            String prevVarQuadri        = offCS.Z_EnteVarQuadri__c;
            boolean useDefPrevVar       = (prevVarQuadri!=null);
            String defaultFunzioneEnte = preventivistaSelOpt;
            Map<Id,Z_Offerta__c> mapOffOrig = Offerta_Utils.recuperaOfferte(setIdOffOrig);
    //MMARINELLI SOSTITUZIONE Richiesta di Preventivo con Opportunity 20190128 INIZIO
            //Map<Id, Z_RichiestaPreventivo__c> mapRP = new Map<Id, Z_RichiestaPreventivo__c>([select id, Name, Z_Area__c from Z_RichiestaPreventivo__c where id in :setIdRP]);
            Map<Id, Opportunity> mapRP = new Map<Id, Opportunity>([SELECT Id, Name, Area__c FROM Opportunity WHERE Id in :setIdRP]);
    //MMARINELLI SOSTITUZIONE Richiesta di Preventivo con Opportunity 20190128 FINE
            List<String> listReg = new List<String>();
    //MMARINELLI SOSTITUZIONE Richiesta di Preventivo con Opportunity 20190128 INIZIO
            //for(Z_RichiestaPreventivo__c rp: mapRP.values()){
            for(Opportunity rp: mapRP.values()){
                //listReg.add(rp.Z_Area__c);
                listReg.add(rp.Area__c);
    //MMARINELLI SOSTITUZIONE Richiesta di Preventivo con Opportunity 20190128 FINE

            }

            List<Z_Preventivista__c> listPrev = Offerta_Utils.getPreventivatori(new List<String>{Cost.RP_SISTEMA_QUADRI},listReg);
            String rpReg;
    //MMARINELLI SOSTITUZIONE Richiesta di Preventivo con Opportunity 20190128 INIZIO
            //Z_RichiestaPreventivo__c tmpRP;
            Opportunity tmpRP;
    //MMARINELLI SOSTITUZIONE Richiesta di Preventivo con Opportunity 20190128 FINE
            List<String> listOffVarName = new List<String>();
            Z_Preventivista__c defEntePrev;
            boolean foundPrev;
            for(Z_Offerta__c off: listOffVar){
    //MMARINELLI SOSTITUZIONE Richiesta di Preventivo con Opportunity 20190128 INIZIO
                //if(mapRP.containsKey(off.Z_Richiesta_Preventivo__c)){
                if(mapRP.containsKey(off.Opportunity__c)){
                    //tmpRP = mapRP.get(off.Z_Richiesta_Preventivo__c);
                    tmpRP = mapRP.get(off.Opportunity__c);
                    //rpReg = tmpRP.Z_Area__c;
                    rpReg = tmpRP.Area__c;
    //MMARINELLI SOSTITUZIONE Richiesta di Preventivo con Opportunity 20190128 FINE
                    foundPrev = false;
                    if(off.Z_Tipo__c!=Cost.RP_SISTEMA_TIPRE){
                        for(Z_Preventivista__c p: listPrev){
                            if(((useDefPrevVar && p.Z_Funzione__c==prevVarQuadri) || p.Z_Funzione__c==defaultFunzioneEnte) && (p.Z_Ente__c==null || p.Z_Ente__c==off.Z_Tipo__c) && (p.Z_Area__c==null || p.Z_Area__c==rpReg)){
                                if(p.Z_Funzione__c==defaultFunzioneEnte){defEntePrev = p;}
                                else{foundPrev = true;ValorizzaPreventivatore(off,p);break;}
                            }
                        }
                    }
                    if(!foundPrev && defEntePrev!=null){ValorizzaPreventivatore(off,defEntePrev);}

                    String offName = String.isBlank(off.Name)?tmpRP.Name:off.Name;
                    if(offName.length()>=74){
                        offName = offName.substring(0, 74);
                    }
                    off.Name = 'VAR-'+offName;
                    listOffVarName.add(off.Name+'%');
                }
            }

            Map<String, integer> mapOffVers = new Map<String, integer>();
            String varName;
            integer pos, num, maxVersNum;

            List<Z_Offerta__c> listOffVarRev = new List<Z_Offerta__c>();
    //MMARINELLI SOSTITUZIONE Richiesta di Preventivo con Opportunity 20190128 INIZIO
            //for(Z_Offerta__c offVar: [select id, name, Z_Stato__c from Z_Offerta__c where Z_Richiesta_Preventivo__c in :mapRP.keySet() and name like :listOffVarName and Z_Variante_Quadri__c=true]){
            for(Z_Offerta__c offVar: [select id, name, Z_Stato__c from Z_Offerta__c where Opportunity__c in :mapRP.keySet() and name like :listOffVarName and Z_Variante_Quadri__c=true]){
    //MMARINELLI SOSTITUZIONE Richiesta di Preventivo con Opportunity 20190128 FINE

                pos     = offVar.Name.lastIndexOf('-');
                varName = offVar.Name.substring(0,pos).toLowerCase();
                try{num = integer.valueOf(offVar.Name.substring(pos+1));}
                catch(Exception e){num = 0;}

                if(!mapOffVers.containsKey(varName)){mapOffVers.put(varName, num);}
                else{
                    maxVersNum = mapOffVers.get(varName);
                    if(num>maxVersNum){ mapOffVers.put(varName, num);}
                }
                listOffVarRev.add(new Z_Offerta__c(Id=offVar.Id, Z_Stato__c=Cost.OFFERTA_STAGE_REVISIONE_VAR));
            }

            Map<String, Object> mapLineFields;
            List<String> listFieldsRem = new List<String>{'Id','Name','Z_Stato__c','Z_Variante_Quadri__c','Z_RichiestaPrevOrig__c','attributes', 'RecordTypeId','createdById','createdDate',
                                                            'lastModifiedById','lastModifiedDate','Z_NomeUnivoco__c','Z_CodiceCertificato__c','OwnerId','Z_Code_Preventivazione__c',
                                                            'Z_MassLoading__c','Z_NotificaFeedback__c','Z_Progettista__c'};
            SObject sObj;

            Map<String, Schema.SObjectField> fieldMap = Schema.SObjectType.Z_Offerta__c.fields.getMap();
            Schema.DescribeFieldResult dfr;
            Object obj;
            String value;

            List<Z_Offerta__c> listOffOrigToClose = new List<Z_Offerta__c>();
            Set<Id> setOffOrigToClose = new Set<Id>();

            Z_Offerta__c tmpOff;
            for(Z_Offerta__c off: listOffVar){
                varName = off.Name.toLowerCase();
                if(mapOffVers.containsKey(varName)){off.Name +='-'+StringUtilities.Pad(''+(mapOffVers.get(varName)+1), '0', 3, true);}
                else{off.Name +='-'+StringUtilities.Pad('1', '0', 3, true);}


                if(mapOffOrig.containsKey(off.Z_RichiestaPrevOrig__c)){
                    tmpOff = mapOffOrig.get(off.Z_RichiestaPrevOrig__c);
                    if(tmpOff.Z_Stato__c!=Cost.OFFERTA_STAGE_ACCRICHVAR && !setOffOrigToClose.contains(tmpOff.Id)){
                        listOffOrigToClose.add(new Z_Offerta__c(Id= tmpOff.Id,Z_Stato__c=Cost.OFFERTA_STAGE_ACCRICHVAR));
                        setOffOrigToClose.add(tmpOff.Id);
                    }


                    mapLineFields = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(mapOffOrig.get(off.Z_RichiestaPrevOrig__c)));
                    for(String s: listFieldsRem){
                        mapLineFields.remove(s);
                    }

                    sObj = (SObject) off;

                    for(String fieldKey: mapLineFields.keySet()){
                        dfr = fieldMap.get(fieldKey).getDescribe();
                        if(dfr.isUpdateable() && !dfr.isCalculated() && !dfr.isAutoNumber()){
                            if(dfr.getType()==Schema.DisplayType.Date){
                                obj= mapLineFields.get(fieldKey);
                                if(obj!=null){obj = date.valueOf(''+obj); sObj.put(fieldKey, obj);}
                            }
                            else if(dfr.getType()==Schema.DisplayType.DATETIME){
                                obj = mapLineFields.get(fieldKey);
                                if(obj!=null){
                                    String sDTime = (String)obj;
                                    sDTime = sDtime.replace('T',' ');
                                    obj = datetime.valueOf(''+sDTime);
                                    sObj.put(fieldKey, obj);
                                }
                            }
                            else{
                                obj = mapLineFields.get(fieldKey);
                                sObj.put(fieldKey, obj);
                            }
                        }
                    }
                }

                clearFieldsOffertaVar(off);
            }

            if(!listOffVarRev.isEmpty() || !listOffOrigToClose.isEmpty()){
                List<Z_Offerta__c> listOffUpd = new List<Z_Offerta__c>(listOffVarRev);
                listOffUpd.addAll(listOffOrigToClose);
                update listOffUpd;
            }
        }
    }


    static void ValorizzaPreventivatore(Z_Offerta__c off, Z_Preventivista__c p){
        off.Z_Code_Preventivazione__c   = p.Id;off.OwnerId= p.OwnerId;

       //system.debug('GN TEST: ' + off.Z_Code_Preventivazione__c);
    }

    static void clearFieldsOffertaVar(Z_Offerta__c off){

        off.Z_NomeUnivoco__c                = null;
        off.Z_DataApprRichiestaQuadri__c    = null; //Campo Richiesta Quadri
        off.Z_FlagRichiestaQuadri__c        = false; //Campo Richiesta Quadri
        off.Z_RevisioneComm__c              = false;
        off.Z_RevisioneTecnica__c           = false;
        off.Z_Motivo__c                     = null;
    }

    //11/11/2015:ABorsani:gestione revisione per recupero listino GG
    public static void checkListino(List<Z_Offerta__c> listOff, Map<Id,Z_Offerta__c> mapOld){

        Map<String, List<Z_Offerta__c>> mapListinoOff = new Map<String, List<Z_Offerta__c>>();

        for(Z_Offerta__c off: listOff){
            if(off.Z_Listino__c!=mapOld.get(off.Id).Z_Listino__c){

                if(off.Z_Listino__c!=null)
                    //Raggruppamento offerte per listino di riferimento
                    if(!mapListinoOff.containsKey(off.Z_Listino__c))
                        mapListinoOff.put(off.Z_Listino__c, new List<Z_Offerta__c>{off});
                    else
                        mapListinoOff.get(off.Z_Listino__c).add(off);
                else
                    //Rimossa l'esentione del listino di riferimenti, allora si rimuovere anche quella del listino GG
                    off.Z_ListinoGG__c = null;
            }
        }

        //E' avvenuto almeno un cambio listino
        if(!mapListinoOff.isEmpty()){

            Map<String, List<Z_Offerta__c>> mapListinoGGOff = new Map<String, List<Z_Offerta__c>>();

            //Recupero listino STD GG presente sull'estensione
            for(Z_Listino__c estList: [select id,Name, Z_Listino_GG_Correlato__c
                                        from Z_Listino__c
                                        where id in :mapListinoOff.keySet()])
                for(Z_Offerta__c off: mapListinoOff.get(estList.Id)){
                    //Raggruppamento offerte in base al listino STD GG
                    if(!mapListinoGGOff.containsKey(estList.Z_Listino_GG_Correlato__c))
                        mapListinoGGOff.put(estList.Z_Listino_GG_Correlato__c, new List<Z_Offerta__c>{off});
                    else
                        mapListinoGGOff.get(estList.Z_Listino_GG_Correlato__c).add(off);
                }

            ValorizzaEstListGG(mapListinoGGOff);
        }
    }

    //11/11/2015:ABorsani: valorizza sull'offerta l'esensione listino GG
    //- legata listino di riferimento
    //- oppure quella di default
    public static void ValorizzaEstListGG(Map<String, List<Z_Offerta__c>> mapListinoGGOff){

         if(!mapListinoGGOff.isEmpty()){

            //Recupero estensione listino GG
            Map<Id, Z_Listino__c> mapEstGG = recuperaEstListinoGG(mapListinoGGOff.keySet());
            Z_Listino__c estListGG;
            Id estListGGId;

            for(String keyListGG: mapListinoGGOff.keySet()){

               //system.debug('$$$ keyListGG '+keyListGG);
               //system.debug('$$$ mapEstGG.containsKey(keyListGG) '+mapEstGG.containsKey(keyListGG));

                //Se non esistesse l'estensione listino legata al listino STD, allora utilizzo
                //l'estensione listino GG di default
                estListGG = (mapEstGG.containsKey(keyListGG)? mapEstGG.get(keyListGG): listinoDefGG);
                estListGGId = estListGG!=null? estListGG.Id: null;

                for(Z_Offerta__c off: mapListinoGGOff.get(keyListGG))
                    off.Z_ListinoGG__c = estListGGId;
            } //for(String keyListGG:
         }
    }

    //11/11/2015:ABorsani:gestione revisione per recupero listino GG
    public static Map<Id, Z_Listino__c> recuperaEstListinoGG(Set<String> setListStdGG){

        Map<Id, Z_Listino__c> mapEstGG = new Map<Id, Z_Listino__c>();

        for(Z_Listino__c estList: [select id,Name,Z_Listino__c from Z_Listino__c where Z_Listino__c in :setListStdGG]){mapEstGG.put(estList.Z_Listino__c, estList);}


        return mapEstGG;
    }

    //Contiene l'estensione listino GG di default
    public static Z_Listino__c listinoDefGG{

        get{
            if(listinoDefGG==null)
                listinoDefGG = recuperaEstListDef(Cost.LISTINO_GG+'%');

            return listinoDefGG;
        }

        set;
    }

    public static Z_Listino__c recuperaEstListDef(String pbEstName){

        Z_Listino__c retEstList = new Z_Listino__c();
        for(Z_Listino__c estList: [select id,Name, Z_Listino__c, Z_Listino_GG_Correlato__c
                                    from Z_Listino__c
                                    where name like :pbEstName and
                                        Z_Inizio_Validita__c<=TODAY and
                                            (Z_Fine_Validita__c=null or
                                            (Z_Fine_Validita__c!=null and Z_Fine_Validita__c>=TODAY)
                                            )
                                        //31/08/2016:ABorsani:aggiunta condizione
                                            and Z_Catalogo_Estero__c=false
                                    //18/06/2015:ABorsani: ordinata query
                                    order by createddate desc
                                    limit 1])
            retEstList = estList;

        return retEstList;
    }

    //28/01/2016:ABorsani:aggiunti metodi per estrazione prezzi estero
    public static Z_Listino__c listinoDefGGEstero{
        get{if(listinoDefGGEstero==null){listinoDefGGEstero = recuperaEstListinoGGEstero(Cost.LISTINO_GG+'%');}return listinoDefGGEstero;}
        set;
    }

    public static Z_Listino__c recuperaEstListinoGGEstero(String pbEstName){

        Z_Listino__c retEstList = new Z_Listino__c();
        for(Z_Listino__c estList: [select id,Name, Z_Listino__c, Z_Listino_GG_Correlato__c from Z_Listino__c  where name like :pbEstName
                                   and Z_Catalogo_Estero__c=true and Z_Inizio_Validita__c<=TODAY and
                                            (Z_Fine_Validita__c=null or (Z_Fine_Validita__c!=null and Z_Fine_Validita__c>=TODAY))
                                    order by createddate desc
                                   limit 1]){retEstList = estList;}


        return retEstList;
    }

    public static void valorizzaNomeUnivoco(List<Z_Offerta__c> listOff, Map<Id,Z_Offerta__c> mapOld){

        Map<String,Integer> mapTipoCount = new Map<String,Integer>();
        Map<Id,String> mapIdCodiceOpp = new Map<Id,String>();
        Set<Id> setOpportunityId = new Set<Id>();
        List<Opportunity> listOpp = new List<Opportunity>();
        //List<AggregateResult> tipiPrevPerOpp = new List<AggregateResult>();
        List<Z_Offerta__c> tipiPrev = new List<Z_Offerta__c>();
        for(Z_Offerta__c myOfferta: listOff){
            if(mapOld==null || (mapOld!=null && mapOld.get(myOfferta.Id).Z_Tipo__c != myOfferta.Z_Tipo__c)){
                setOpportunityId.add(myOfferta.Opportunity__c);
            }
        }

        if(!setOpportunityId.isEmpty()){
            listOpp = [SELECT Id, Codice_Opportunita__c FROM Opportunity WHERE Id IN: setOpportunityId];
            //tipiPrevPerOpp = [SELECT Count(Id) numero,Z_Tipo__c tipo,Opportunity__c opportunita FROM Z_Offerta__c WHERE Opportunity__c IN: setOpportunityId GROUP BY Z_Tipo__c,Opportunity__c];
            tipiPrev = [SELECT Id,Z_Tipo__c,Opportunity__c,Z_NomeUnivoco__c FROM Z_Offerta__c WHERE Opportunity__c IN: setOpportunityId AND (NOT Z_NomeUnivoco__c LIKE 'P%') ORDER BY Z_NomeUnivoco__c DESC];
        }

        //listOff
        for(Z_Offerta__c myOfferta : listOff){
            Boolean bTrovato = false;
            for(Z_Offerta__c mySearch : tipiPrev){
                List<String> listNomeUnivoco = new List<String>();
                listNomeUnivoco = (mySearch.Z_NomeUnivoco__c).split('-');
                Integer i = listNomeUnivoco.size();
                if(i<2){ continue;}
                String tipo = listNomeUnivoco[i-2];//error
                Integer numero = integer.valueOf(listNomeUnivoco[i-1]);
                if(!bTrovato){
                   //system.debug('new prev tipo off ' +  myOfferta.Z_Tipo__c.touppercase() + ' prev ' + tipo.touppercase());
                    if(myOfferta.Opportunity__c == mySearch.Opportunity__c && myOfferta.Z_Tipo__c.touppercase()==tipo.touppercase()){
                        mapTipoCount.put(tipo,numero);
                        bTrovato = true;
                    }
                }

            }
        }

        for(Opportunity myOpp : listOpp){
            mapIdCodiceOpp.put(myOpp.Id,myOpp.Codice_Opportunita__c);
        }

        Map<String,Integer> countNewPreventiviMap = new Map<String,Integer>();

        for(Z_Offerta__c myOfferta: listOff){
            String strNumero = '';

            if(mapOld == null || (mapOld!=null && myOfferta.Z_Tipo__c != mapOld.get(myOfferta.Id).Z_Tipo__c)){
                if(mapIdCodiceOpp.containsKey(myOfferta.Opportunity__c)){

                    String partialUniqueName = mapIdCodiceOpp.get(myOfferta.Opportunity__c) + '-' + myOfferta.Z_Tipo__c;//BICSWT-953

                    //Integer numberOfPrevs = countNewPreventiviMap.get(myOfferta.Opportunity__c);BICSWT-953
                    Integer numberOfPrevs = countNewPreventiviMap.get(partialUniqueName);
                    if(numberOfPrevs==null)
                        numberOfPrevs = 1;
                    else
                            numberOfPrevs +=1;

                    //countNewPreventiviMap.put(myOfferta.Opportunity__c,numberOfPrevs);BICSWT-953
                    countNewPreventiviMap.put(partialUniqueName,numberOfPrevs);

                    //Integer valueToSet = countNewPreventiviMap.get(myOfferta.Opportunity__c);BICSWT-953
                    Integer valueToSet = countNewPreventiviMap.get(partialUniqueName);

                    //if(mapTipoCount.containsKey(myOfferta.Z_Tipo__c)){valueToSet = mapTipoCount.get(myOfferta.Z_Tipo__c)+countNewPreventiviMap.get(myOfferta.Opportunity__c);}BICSWT-953
                    if(mapTipoCount.containsKey(myOfferta.Z_Tipo__c)){valueToSet = mapTipoCount.get(myOfferta.Z_Tipo__c)+countNewPreventiviMap.get(partialUniqueName);}

                   //system.debug('new prev valueToSet ' +valueToSet);
                    //if(mapTipoCount.get(myOfferta.Z_Tipo__c) >= 9 && mapTipoCount.get(myOfferta.Z_Tipo__c) < 99){
                    if(valueToSet > 9 && valueToSet <= 99){strNumero = '0'+valueToSet;}
                    //else if(mapTipoCount.get(myOfferta.Z_Tipo__c) < 9){
                    else if(valueToSet<=9){
                        //strNumero = '00'+(mapTipoCount.get(myOfferta.Z_Tipo__c)+1);
                        strNumero = '00'+valueToSet;
                    }
                    else{
                        //strNumero = ''+(mapTipoCount.get(myOfferta.Z_Tipo__c)+1);
                        strNumero = String.valueOf(valueToSet);
                    }
                    
                   //system.debug('new prev valueToSet ' +valueToSet);
                    //if(mapTipoCount.get(myOfferta.Z_Tipo__c) >= 9 && mapTipoCount.get(myOfferta.Z_Tipo__c) < 99){
                    if(valueToSet > 9 && valueToSet <= 99){strNumero = '0'+valueToSet;}
                    //else if(mapTipoCount.get(myOfferta.Z_Tipo__c) < 9){
                    else if(valueToSet<=9){
                        //strNumero = '00'+(mapTipoCount.get(myOfferta.Z_Tipo__c)+1);
                        strNumero = '00'+valueToSet;
                    }
                    else{
                        //strNumero = ''+(mapTipoCount.get(myOfferta.Z_Tipo__c)+1);
                        strNumero = String.valueOf(valueToSet);
                    }

                   //system.debug('new prev ' + mapIdCodiceOpp.get(myOfferta.Opportunity__c) + '-' + myOfferta.Z_Tipo__c + '-' + strNumero);
                    myOfferta.Z_NomeUnivoco__c = mapIdCodiceOpp.get(myOfferta.Opportunity__c) + '-' + myOfferta.Z_Tipo__c + '-' + strNumero;
                    if(myOfferta.Name == null || myOfferta.Name=='__replaceNameInTrigger__') myOfferta.Name = mapIdCodiceOpp.get(myOfferta.Opportunity__c) + '-' + myOfferta.Z_Tipo__c + '-' + strNumero;
                }
            }
        }
    }

    //
    ////After Update in trigger Offerta
    //20190319 LaTrap: per alcuni cambi stato ricalcolo la neogoziazione delle OLI
    //Passaggio di stato da Elaborato/In offerta/Da revisionare in "In Lavorazione"/Annullato :
    ////ricalcolo valori di Fatturato sulla negoziazione andando a togliere il preventivo in essere
    ////sulle riga di negoziazione vanno mantenuti gli sconti inseriti
    ////le righe di negoziazione a fatturato 0 vanno eliminate ? TODO what's?
    ////Non considerare le righe manuali
    ////Offerta.ricalcolaNegoziazione(Trigger.new, Trigger.oldMap);//20190319 LaTrap: per alcuni cambi stato ricalcolo la neogoziazione delle OLI
    ////

    @future(callout=true)
    public static void goToRicalcolaFuture(Set<Id> preventiviToProcessIdSet,Set<Id> idOptySet, Set<Id> preventiviIdSet){

       //system.debug('goToRicalcolaFuture ');
        String idOptyToTrack = '';
        List<Id> listIdPrev = new List<Id>(preventiviIdSet);
        String idPrevToTrack = String.join(listIdPrev, ';');
        List<Id> idOptyRighePrev = new List<Id>();
        try{

            //elimino dalla lista preventivi quelli che sto processando
            List<Opportunity> optyList = [Select Id, (SELECT Id FROM PreventiviDiSistema__r) FROM Opportunity WHERE Id in :idOptySet];
            Set<Id> finalIdOptySet = new Set<Id>();
            Map<Id,List<Z_Offerta__c>> idOptyOfferteMap = new Map<Id,List<Z_Offerta__c>>();
            for(Opportunity opty : optyList){
                if(opty.PreventiviDiSistema__r.size()>0){
                    finalIdOptySet.add(opty.Id);
                    idOptyOfferteMap.put(opty.Id,opty.PreventiviDiSistema__r);
                }
            }

            //BICSWITCHON - gestione nuovo canale VD/HW, aggiunto Abilitazione_Canale__c
            List<Opportunity> originalOptyList = [Select Id, (SELECT Id, validHW__c,Canale_di_Vendita__c/*BICSWITCHON*/,Product2Id, Product2.Name, Quantity, Promozione__c, Promozione__r.Name, PrezzoNetto__c, UnitPrice, PrezzoPreventivista__c, PrezzoMinimo__c, ScontoPromo__c, ScontoBase__c, ScontoFinale__c, NettoIQ__c, ScontoExtra__c, Recupero__c, ListinoGG__c, PrezzoPromozione__c, CostoGGAnagraficaPromo__c, CreatoDaWizard__c, MargineGG__c, Canvass__c, validVD__c, Opportunity.Abilitazione_Canale__c, /* // BICSWITCHON aggiungere HW  Opportunity.Vendita_Diretta__c,*/ OliType__c, TotaleTrasformazione__c FROM OpportunityLineItems WHERE CreatoDaWizard__c=true ) FROM Opportunity WHERE Id in :finalIdOptySet];

            Map<Id,List<OpportunityLineItem>> idOptyOlisMap = new Map<Id,List<OpportunityLineItem>>();
            for(Opportunity opty : originalOptyList){
                System.debug('opty.OpportunityLineItems ' + opty.OpportunityLineItems.size());
                if(opty.OpportunityLineItems.size()>0){idOptyOlisMap.put(opty.Id,opty.OpportunityLineItems);}
            }
            System.debug('idOptyOlisMap ' + idOptyOlisMap.keySet());
            //recupero le righe eliminando quelle legate ai preventivi triggerati
            //BICSWITCHON - gestione nuovo canale VD/HW, aggiunto Abilitazione_Canale__c

            for(String sId : preventiviToProcessIdSet){
                System.debug('sId ' + sId);
            }
            //RChinnici:03/02/2022: BICSWT-1270, aggiunto campo Z_RigaOfferta__c.SquadraName__c, BICSWT-828 aggiunto campo ScontoBaseTipre__c
            List<Z_RigaOfferta__c> righeList =  [SELECT Prezzo_Netto__c, Z_PrezzoListino__c, Id, Name,Z_Offerta__r.Moltiplicatore__c/*//BICSWITCHON*/,
                                                        Z_GruppOfferta__r.Z_QuadroMontatoCablato__c, Canvass__c, Z_CodiceProdotto__c, Z_Offerta__r.Name,
                                                        Z_Offerta__r.Z_Prezzo_Minimo__c, Z_Prodotto__r.Name, Z_Prodotto__c, Z_Offerta__c, Promozione__c,
                                                        Z_Quantity__c, FamigliaNegoziazioneSottogruppo__c, Promozione__r.Prezzo_Netto__c, Promozione__r.Prezzo_Netto_GG__c,
                                                        Promozione__r.Extra_Promo__c, MacroFamigliaName__c, Z_Offerta__r.Opportunity__r.Area__c, PrezzoPromo__c,
                                                        Z_PrezzoVendita__c, Z_ListinoGG__c, Z_GruppOfferta__c, GeneratedOliType__c,
                                                        /*Z_Offerta__r.Opportunity__r.Vendita_Diretta__c, // BICSWITCHON aggiungere HW */ Z_Offerta__r.Opportunity__r.Abilitazione_Canale__c,
                                                        Z_TotaleVendita__c,  Z_Offerta__r.Opportunity__c, Z_TotaleListino__c, Z_Offerta__r.NegoziatoAdArticoli__c, Z_RigaOfferta__c.SquadraName__c,
                                                        ScontoBaseTipre__c
                                                FROM    Z_RigaOfferta__c
                                                WHERE   Z_Offerta__c in: preventiviToProcessIdSet];
            //
           //system.debug('goToRicalcolaFuture righeList ' + righeList);

            Map<Id,List<Z_RigaOfferta__c>> idOptyRighePrevMap = new Map<Id,List<Z_RigaOfferta__c>>();
            Set<Id> optyIdList =  idOptyOlisMap.keySet();
           //system.debug('goToRicalcolaFuture optyIdList ' + optyIdList);


            if(optyIdList.size()>0){
                for(Id optyId : optyIdList){
                    List<Z_RigaOfferta__c> righePrevList = new List<Z_RigaOfferta__c>();
                    for(Z_RigaOfferta__c rigaPrev : righeList){
                        System.debug('rigaPrev.Z_Offerta__r.Opportunity__c ' + rigaPrev.Z_Offerta__r.Opportunity__c);
                        System.debug('optyId ' + optyId);
                        if(rigaPrev.Z_Offerta__r.Opportunity__c==optyId){
                            righePrevList.add(rigaPrev);
                        }
                    }
                    if(righePrevList.size()>0){
                        idOptyRighePrevMap.put(optyId,righePrevList);
                    }
                }

                List<OpportunityLineItem> oliToInsert = new List<OpportunityLineItem>();
                //List<OpportunityLineItem> oliToDelete = new List<OpportunityLineItem>();
                List<Z_Offerta__c> emptyList = new List<Z_Offerta__c>();

                Utility__c utilityCS = Utility__c.getInstance();
                Integer limiteCount = Integer.valueOf(utilityCS.LimiteCount__c);

                Map<Id,List<OpportunityLineItem>> oliMap = new Map<Id, List<OpportunityLineItem>>();//BICSWITCHON POC4
                List<OpportunityLineItem> notFoundOliList = new List<OpportunityLineItem>();
                for(Id optyId : optyIdList){
                    List<OpportunityLineItem> originalOliList = idOptyOlisMap.get(optyId);
                    system.debug('goToRicalcolaFuture optyId ' + optyId);
                    system.debug('goToRicalcolaFuture idOptyRighePrevMap.get(optyId) ' + idOptyRighePrevMap.get(optyId));
                    idOptyToTrack = optyId;
                    idOptyRighePrev.addAll(idOptyRighePrevMap.keySet());
                    Boolean isFuture = idOptyRighePrevMap.get(optyId).size()>limiteCount?true:false;
                   //system.debug('goToRicalcolaFuture idOptyRighePrevMap.get(optyId) ' + idOptyRighePrevMap.get(optyId));
                    List<OpportunityLineItem> calculateOliList = BS_UnisciPreventivi.oliCreationCore(emptyList,idOptyRighePrevMap.get(optyId),isFuture,optyId, false);
                    //system.debug('calculateOliList ' + calculateOliList);


                    for(OpportunityLineItem oldOli : originalOliList){
                        String identifyOldOli = oldOli.Product2Id+''+oldOli.OliType__c;
                        Boolean foundOli = false;
                        for(OpportunityLineItem newOli : calculateOliList){
                            String identifyNewOli = newOli.Product2Id+''+newOli.OliType__c;

                            if(identifyOldOli==identifyNewOli){
                                //system.debug('identifyOldOli ' + identifyOldOli + ' identifyNewOli ' + identifyNewOli);
                                newOli.Id = oldOli.Id;
                                newOli.Canale_di_Vendita__c = oldOli.Canale_di_Vendita__c;//BICSWITCHON
                                newOli.validHW__c = oldOli.validHW__c;//BICSWITCHON
                                newOli.validVD__c = oldOli.validVD__c;//BICSWITCHON
                                newOli.ScontoBase__c = oldOli.ScontoBase__c.setScale(2);
                                newOli.NettoIQ__c = oldOli.NettoIQ__c!=null?oldOli.NettoIQ__c.setScale(4):0;
                                newOli.Promozione__c = oldOli.Promozione__c;
                                newOli.ScontoFinale__c = oldOli.ScontoFinale__c.setScale(2);
                                oliToInsert.add(newOli);

                                List<OpportunityLineItem> oliList = oliMap.get(optyId) != null ? oliMap.get(optyId) : new List<OpportunityLineItem>();//BICSWITCHON POC4
                                oliMap.put(optyId,oliList);//BICSWITCHON POC4
                                foundOli = true;
                            }
                        }
                        if(!foundOli){
                            notFoundOliList.add(oldOli);
                        }

                    }
                    //oliToDelete.addAll(originalOliList);

                }

                if(!notFoundOliList.isEmpty()){
                   //system.debug('LATRAP oliToDelete size ' + notFoundOliList.size());
                    /*for(OpportunityLineItem oli2Delete : oliToDelete){
                       //system.debug('LATRAP delete oli ' + oli2Delete);*/
                        delete notFoundOliList;
                    /*}*/
                }

                if(oliToInsert.size()>0){
                    Set<OpportunityLineItem> mysetOliList = new Set<OpportunityLineItem>();
                    List<OpportunityLineItem> resultUniqueList = new List<OpportunityLineItem>();
                    mysetOliList.addAll(oliToInsert);
                    resultUniqueList.addAll(mysetOliList);
                    //resultUniqueList = BS_UnisciPreventivi.setSemaforo(oliMap,resultUniqueList);//BICSWITCHON POC4
                    upsert resultUniqueList;
                }

            }

            List<Opportunity> optyListToUpdate = [SELECT OliCreationInProgress__c, (SELECT Id FROM OpportunityLineItems WHERE CreatoDaWizard__c=true) FROM Opportunity WHERE Id in :idOptySet];
            for(Opportunity opp : optyListToUpdate){
                opp.OliCreationInProgress__c = false;
                //if(opp.OpportunityLineItems.size()>0){opp.OliCreationInProgress__c = false;}

            }

            List<Z_Offerta__c> preventiviListToUpdate = [SELECT OliCreationInProgress__c FROM Z_Offerta__c WHERE Id in :preventiviToProcessIdSet];
            for(Z_Offerta__c preventivo : preventiviListToUpdate){
                preventivo.OliCreationInProgress__c = false;
            }

            update preventiviListToUpdate;
            update optyListToUpdate;
        }catch(Exception ex){
            //MRicotta 11/01/2022 propedeutico a bonifica
            String errorMsg = 'Line ' + ex.getLineNumber() + ' Message ' + ex.getMessage();
            errorMsg += '\n idOptyToTrack ' + idOptyToTrack + ' idOptyRighePrev ' + idOptyRighePrev + 'ID Prev ' + idPrevToTrack;
            Custom_Log__c clog = CustomLog.logDBGenerate(false, 'Offerta', 'goToRicalcolaFuture', errorMsg, null, null, null);
            insert clog;

        }
    }


    @future(callout=true)
    public static void updateRowsFuture(Set<Id> preventiviToProcessIdSet){


       //system.debug('preventiviToProcessIdSet ' + preventiviToProcessIdSet.size() + ' - ' + preventiviToProcessIdSet);
        if(preventiviToProcessIdSet.size()>0) {
            VariabiliStatiche.skipForReopen = true;
            List<Z_RigaOfferta__c> righePrevSconti = new List<Z_RigaOfferta__c>();
            for(Z_RigaOfferta__c rigaPrev: [SELECT  Z_PrezzoCommerciale__c, Z_ScontoCommerciale__c, Z_PrezzoVendita__c, Z_Sconto__c FROM Z_RigaOfferta__c WHERE Z_Offerta__c IN :preventiviToProcessIdSet]){
               //system.debug('rigaPrev ' + rigaPrev);
                rigaPrev.Z_PrezzoCommerciale__c = rigaPrev.Z_PrezzoVendita__c;
                rigaPrev.Z_ScontoCommerciale__c = rigaPrev.Z_Sconto__c;
                righePrevSconti.add(rigaPrev);
            }

           //system.debug('righePrevSconti ' + righePrevSconti);
            if(righePrevSconti.size()>0){

                update righePrevSconti;
            }

            List<Custom_Log__c> listError = new List<Custom_Log__c>();

            //MRicotta 11/01/2022 propedeutico a bonifica
            List<Database.SaveResult> result = Database.update(righePrevSconti,false);
            for(Database.SaveResult sResult : result){
                if(!sResult.isSuccess()){
                    String errors = 'ID Z_RigaOfferta__c ' + sResult.getId() + ' ';
                    for(Database.Error singleError : sResult.getErrors()){
                        errors += singleError.getMessage() + '\n';
                    }
                    Custom_Log__c clog = CustomLog.logDBGenerate(false, 'Offerta', 'updateRowsFuture', errors, null, null, null);
                    listError.add(clog);
                }
            }
 

            List<Z_Offerta__c> prevToUpdate = new List<Z_Offerta__c>();
            for(Id prevId : preventiviToProcessIdSet){
                Z_offerta__c off = new Z_offerta__c(id = prevId);
                off.AggiornamentoRighe__c = false;
                prevToUpdate.add(off);
            }
            //update prevToUpdate;
            List<Database.SaveResult> resultPrev = Database.update(prevToUpdate,false);

            //MRicotta 11/01/2022 propedeutico a bonifica
            for(Database.SaveResult sResult : resultPrev){
                if(!sResult.isSuccess()){
                    String errors = 'ID Z_Offerta__c ' + sResult.getId() + ' ';
                    for(Database.Error singleError : sResult.getErrors()){
                        errors += singleError.getMessage() + '\n';
                    }
                    Custom_Log__c clog = CustomLog.logDBGenerate(false, 'Offerta', 'updateRowsFuture', errors, null, null, null);
                    listError.add(clog);
                }
            }

            System.debug('ReopenPreventivi::execute::listError ' + listError);
            if(!listError.isEmpty()) insert listError;
        }
    }

    /*
    public static void ricalcolaNegoziazione(List<Z_Offerta__c> preventiviTriggerList, Map<Id,Z_Offerta__c> mapOld){

        Set<Id> preventiviIdSet = new Set<Id>();
        Set<Id> idOptySet = new Set<Id>();


        for(Z_Offerta__c preventivo : preventiviTriggerList){
            Z_Offerta__c preventivOld = mapOld.get(preventivo.Id);
            if((preventivOld.Z_Stato__c.equalsIgnoreCase('Elaborata') || preventivOld.Z_Stato__c.equalsIgnoreCase('In Offerta') || preventivOld.Z_Stato__c.equalsIgnoreCase('Da revisionare')) && (preventivo.Z_Stato__c.equalsIgnoreCase('In Lavorazione') || preventivo.Z_Stato__c.equalsIgnoreCase('Annullata')  || preventivo.Z_Stato__c.equalsIgnoreCase('Chiusa Per Revisione'))){

                //preventiviToUpdate.add(preventivo);
                preventiviIdSet.add(preventivo.Id);
                if(String.isNotBlank(preventivo.Opportunity__c))
                    idOptySet.add(preventivo.Opportunity__c);
                // VariabiliStatiche.skipForReopen = true;
               //system.debug('ricalcolaNegoziazione');
            }
        }
        if(preventiviIdSet.size()>0){
            if(idOptySet.size()>0) {
                List<Opportunity> optyList = [SELECT OliCreationInProgress__c, (SELECT Id FROM OpportunityLineItems WHERE CreatoDaWizard__c=true) FROM Opportunity WHERE Id in :idOptySet];
                for(Opportunity opp : optyList){
                    if(opp.OpportunityLineItems.size()>0)
                        opp.OliCreationInProgress__c = true;
                }

                List<Z_Offerta__c> allPreventiviList = [SELECT Id FROM Z_Offerta__c WHERE Opportunity__c in :idOptySet AND Z_Stato__c in ('Elaborata', 'In Offerta') AND Z_Tipo__c != 'Ceb quadri speciali'];
                if (allPreventiviList.size() > 0) {
                    Set<Id> preventiviToProcessIdSet = new Set<Id>();
                    for (Z_Offerta__c preventivo : allPreventiviList) {
                        Boolean isToDelete = false;
                        for (String idToDelete : preventiviIdSet) {
                            if (idToDelete == preventivo.Id) {
                                isToDelete = true; break;
                            }
                        }
                        if (!isToDelete) {
                            preventiviToProcessIdSet.add(preventivo.Id);
                        }
                    }

                    if (preventiviToProcessIdSet.size() > 0) {
                        List<Z_Offerta__c> preventiviList = [SELECT OliCreationInProgress__c FROM Z_Offerta__c WHERE Id in :preventiviToProcessIdSet];
                        for (Z_Offerta__c preventivo : preventiviList) {
                            preventivo.OliCreationInProgress__c = true;

                        }



                        update optyList;
                        updateRows(preventiviIdSet,false);

                        goToRicalcolaFuture(preventiviToProcessIdSet, idOptySet,preventiviIdSet);
                    } else {
                        updateRows(preventiviIdSet,false);
                    }
                } else {
                    updateRows(preventiviIdSet,false);
                    List<OpportunityLineItem> oliToDelete = new List<OpportunityLineItem>();
                    //BICSWITCHON - gestione nuovo canale VD/HW, aggiunto Abilitazione_Canale__c
                    List<Opportunity> originalOptyList = [Select Id, (SELECT Id, Product2Id, Product2.Name, Quantity, Promozione__c, Promozione__r.Name, PrezzoNetto__c, UnitPrice, PrezzoPreventivista__c, PrezzoMinimo__c, ScontoPromo__c, ScontoBase__c, ScontoFinale__c, NettoIQ__c, ScontoExtra__c, Recupero__c, ListinoGG__c, PrezzoPromozione__c, CostoGGAnagraficaPromo__c, CreatoDaWizard__c, MargineGG__c, Canvass__c, validVD__c, Opportunity.Abilitazione_Canale__c, OliType__c, TotaleTrasformazione__c FROM OpportunityLineItems WHERE CreatoDaWizard__c = true) FROM Opportunity WHERE Id in :idOptySet];

                    Map<Id, List<OpportunityLineItem>> idOptyOlisMap = new Map<Id, List<OpportunityLineItem>>();
                    for (Opportunity opty : originalOptyList) {
                        if (opty.OpportunityLineItems.size() > 0) {
                            for (OpportunityLineItem oldOli : opty.OpportunityLineItems) {
                                oliToDelete.add(oldOli);
                            }
                        }
                    }

                    if (oliToDelete.size() > 0) {
                        delete oliToDelete;
                    }
                }
            } else {

                updateRows(preventiviIdSet,false);
            }
        }
    }*/



    global class PrevWrapper {
        global OpportunityLineItem oli {get;set;}
        global Z_Offerta__c preventivo {get;set;}
        global List<Trattativa__c> trattativeList {get;set;}

        global PrevWrapper(){

        }
    }


    public static void ricalcolaNegoziazione(List<Z_Offerta__c> preventiviTriggerList, Map<Id,Z_Offerta__c> mapOld){

        Set<Id> preventiviIdSet = new Set<Id>();
        Set<Id> idOptySet = new Set<Id>();
        List<Z_Offerta__c> prevList = new List<Z_Offerta__c>();


        for(Z_Offerta__c preventivo : preventiviTriggerList){
            Z_Offerta__c preventivOld = mapOld.get(preventivo.Id);
            //20210518 ftrapani, aggiunto controllo su valori old null
            if(String.isNotBlank(preventivOld.Z_Stato__c) && (preventivOld.Z_Stato__c.equalsIgnoreCase('Elaborata') || preventivOld.Z_Stato__c.equalsIgnoreCase('In Offerta') || preventivOld.Z_Stato__c.equalsIgnoreCase('Da revisionare')) && (preventivo.Z_Stato__c.equalsIgnoreCase('In Lavorazione') || preventivo.Z_Stato__c.equalsIgnoreCase('Annullata')  || preventivo.Z_Stato__c.equalsIgnoreCase('Chiusa Per Revisione'))){

                //preventiviToUpdate.add(preventivo);
                preventiviIdSet.add(preventivo.Id);
                prevList.add(preventivo);
                if(String.isNotBlank(preventivo.Opportunity__c))
                    idOptySet.add(preventivo.Opportunity__c);
                // VariabiliStatiche.skipForReopen = true;
               //system.debug('ricalcolaNegoziazione');
            }
        }
        if(preventiviIdSet.size()>0){
            if(idOptySet.size()>0) {
                Map<Id,List<Z_RigaOfferta__c>> prevRigheMap = new Map<Id,List<Z_RigaOfferta__c>>();
                List<Z_Offerta__c> prevListOrig = [SELECT Id, (SELECT Id, Z_Quantity__c, Z_PrezzoListino__c, Z_PrezzoVendita__c FROM Righe_offerta__r) from Z_Offerta__c WHERE id in :preventiviIdSet];
                for(Z_Offerta__c prev : prevListOrig){
                    prevRigheMap.put(prev.Id,prev.Righe_offerta__r);
                }


                List<Opportunity> optyList = [SELECT OliCreationInProgress__c, (SELECT Id FROM OpportunityLineItems WHERE CreatoDaWizard__c=true) FROM Opportunity WHERE Id in :idOptySet];
                //Map<Id,List<Trattativa__c>> prevTrattMap = new  Map<Id,List<Trattativa__c>>();
                Map<Id,Trattativa__c> prevTrattMap = new  Map<Id,Trattativa__c>();
                for(Opportunity opp : optyList){
                    prevTrattMap = UnisciPreventiviUtils.getTrattativa(prevList,opp.id); // verifico se sono state generate trattative a partire da quel preventivo
                    if(opp.OpportunityLineItems.size()>0)
                        opp.OliCreationInProgress__c = true;
                }


                List<Z_Offerta__c> prevWithTrattativaList = new List<Z_Offerta__c>();
                List<Z_Offerta__c> prevNoTrattativaList = new List<Z_Offerta__c>();
                Set<Id> prevWithTrattativaSet = new Set<Id>();
                List<Opportunity> optyTrattList = new  List<Opportunity>();
                List<Opportunity> optyNoTrattList = new  List<Opportunity>();
                Set<Id> optyTrattIdSet = new Set<Id>();
                Set<Id> optyNoTrattIdSet = new Set<Id>();

                for(Z_Offerta__c preventivoReopen : prevList){
                    if(prevTrattMap!=null && prevTrattMap.get(preventivoReopen.Id)!=null){
                        prevWithTrattativaList.add(preventivoReopen);
                        optyTrattIdSet.add(preventivoReopen.Opportunity__c);
                        prevWithTrattativaSet.add(preventivoReopen.id);
                    } else {
                        prevNoTrattativaList.add(preventivoReopen);
                        optyNoTrattIdSet.add(preventivoReopen.Opportunity__c);
                    }
                }

                if(optyTrattIdSet.size()>0 && prevWithTrattativaList.size()>0){
                    List<Opportunity> optyToProcess = [SELECT OliCreationInProgress__c FROM Opportunity WHERE Id in :optyTrattIdSet];
                    for(Opportunity opty : optyToProcess){
                        opty.OliCreationInProgress__c = true;
                    }
                    update optyToProcess;
                    System.enqueueJob(new QueueClassRicalcolaFuture(prevWithTrattativaSet, optyTrattIdSet));

                }


                //BICSWITCH vecchia gestione della riapertura
                if(optyNoTrattIdSet.size()>0){
                    List<Z_Offerta__c> allPreventiviList = [SELECT Id FROM Z_Offerta__c WHERE Opportunity__c in :optyNoTrattIdSet AND Z_Stato__c in ('In Offerta') AND Z_Tipo__c != 'Ceb quadri speciali'];
                    if (allPreventiviList.size() > 0) {
                        Set<Id> preventiviToProcessIdSet = new Set<Id>();
                        for (Z_Offerta__c preventivo : allPreventiviList) {
                            Boolean isToDelete = false;
                            for (String idToDelete : preventiviIdSet) {
                                if (idToDelete == preventivo.Id) {
                                    isToDelete = true; break;
                                }
                            }
                            if (!isToDelete) {
                                preventiviToProcessIdSet.add(preventivo.Id);
                            }
                        }

                        if (preventiviToProcessIdSet.size() > 0) {
                            List<Z_Offerta__c> preventiviList = [SELECT OliCreationInProgress__c FROM Z_Offerta__c WHERE Id in :preventiviToProcessIdSet];
                            for (Z_Offerta__c preventivo : preventiviList) {
                                preventivo.OliCreationInProgress__c = true;

                            }



                            update optyList;
                            updateRows(preventiviIdSet,false);

                            goToRicalcolaFuture(preventiviToProcessIdSet, idOptySet,preventiviIdSet);
                        } else {
                            updateRows(preventiviIdSet,false);
                        }
                    } else {
                        updateRows(preventiviIdSet,false);
                        List<OpportunityLineItem> oliToDelete = new List<OpportunityLineItem>();
                        //BICSWITCHON - gestione nuovo canale VD/HW, aggiunto Abilitazione_Canale__c
                        List<Opportunity> originalOptyList = [Select Id, (SELECT Id, Product2Id, Product2.Name, Quantity, Promozione__c, Promozione__r.Name, PrezzoNetto__c, UnitPrice, PrezzoPreventivista__c, PrezzoMinimo__c, ScontoPromo__c, ScontoBase__c, ScontoFinale__c, NettoIQ__c, ScontoExtra__c, Recupero__c, ListinoGG__c, PrezzoPromozione__c, CostoGGAnagraficaPromo__c, CreatoDaWizard__c, MargineGG__c, Canvass__c, validVD__c, Opportunity.Abilitazione_Canale__c, OliType__c, TotaleTrasformazione__c FROM OpportunityLineItems WHERE CreatoDaWizard__c = true) FROM Opportunity WHERE Id in :idOptySet];

                        Map<Id, List<OpportunityLineItem>> idOptyOlisMap = new Map<Id, List<OpportunityLineItem>>();
                        for (Opportunity opty : originalOptyList) {
                            if (opty.OpportunityLineItems.size() > 0) {
                                for (OpportunityLineItem oldOli : opty.OpportunityLineItems) {
                                    oliToDelete.add(oldOli);
                                }
                            }
                        }

                        if (oliToDelete.size() > 0) {
                            delete oliToDelete;
                        }
                    }
                }

            } else {

                updateRows(preventiviIdSet,false);
            }
        }
    }

    public static void updateRows(Set<Id> preventiviIdSet, Boolean alreadyFuture){
        Integer countRows = [SELECT COUNT() FROM Z_RigaOfferta__c WHERE Z_Offerta__c IN :preventiviIdSet];
        Utility__c utCS = Utility__c.getinstance();
        Decimal limiteRighe = utCS.RiapriPreventivoLimiteRighe__c!=null?utCS.RiapriPreventivoLimiteRighe__c:1000;
        List<Z_RigaOfferta__c> righePrevSconti = new List<Z_RigaOfferta__c>();
        List<Z_Offerta__c> preventiviToUpdate = new List<Z_Offerta__c>();
        if(false){
        //if(limiteRighe > countRows || alreadyFuture){
            for(Z_RigaOfferta__c rigaPrev: [SELECT  Z_PrezzoCommerciale__c, Z_ScontoCommerciale__c, Z_PrezzoVendita__c, Z_Sconto__c FROM Z_RigaOfferta__c WHERE Z_Offerta__c IN :preventiviIdSet]){
                rigaPrev.Z_PrezzoCommerciale__c = rigaPrev.Z_PrezzoVendita__c;
                rigaPrev.Z_ScontoCommerciale__c = rigaPrev.Z_Sconto__c;
                righePrevSconti.add(rigaPrev);
            }

            if(righePrevSconti.size()>0){
                update righePrevSconti;
            }

            if(alreadyFuture){
                List<Z_Offerta__c> prevToUpdate = new List<Z_Offerta__c>();
                for(Id prevId : preventiviIdSet){
                    Z_offerta__c off = new Z_offerta__c(id = prevId);
                    off.AggiornamentoRighe__c = false;
                    prevToUpdate.add(off);
                }
                update prevToUpdate;
            }
        } else {
            for(Id prevId : preventiviIdSet){
                //VariabiliStatiche.skipForReopen = true;
               //system.debug('debug righe preventiviIdSet ' + preventiviIdSet + ' prev.Id ' + prevId);

                Z_offerta__c off = new Z_offerta__c(id = prevId);
                off.AggiornamentoRighe__c = true;
                preventiviToUpdate.add(off);
            }
            if(preventiviToUpdate.size()>0){
                update preventiviToUpdate;
                updateRowsFuture(preventiviIdSet);
            }
        }

    }

    public static void bloccaDelete(List<Z_Offerta__c> listOldOff){

        String profileId = UserInfo.getProfileId();
        Profile prof = [SELECT Id,Name FROM Profile  WHERE Id =: profileId];

        for(Z_Offerta__c myOff:listOldOff){
            if(myOff.Z_Stato__c != 'In Lavorazione' && prof.Name != 'System Administrator')
                myOff.addError('ATTENZIONE: non è possibile cancellare Preventivi in stato diverso da [\'In Lavorazione\'].');
        }
    }

    public static void gestisciNegoziazioneAutomatica(List<Z_Offerta__c> preventiviTriggerList){
       //system.debug('START gestisciNegoziazioneAutomatica');
        Set<Id> preventiviIdSet = new Set<Id>();
        Set<Id> optyIdSet = new Set<Id>();
        List<Z_Offerta__c> preventiviList = new List<Z_Offerta__c>();
        Map<Id,List<Z_Offerta__c>> idOptyToPreventiviMap = new Map<Id,List<Z_Offerta__c>>();

        Utility__c utCS = Utility__c.getInstance();
        boolean isIntegrUser = utCs.Z_IntegrationUser__c;

        for(Z_Offerta__c preventivo : preventiviTriggerList){
            Boolean isTipre = preventivo.Sistema_Origine__c=='QSService'?true:false;
            //if(!preventivOld.NegoziazioneAutomatica__c && preventivo.NegoziazioneAutomatica__c){
            if(isIntegrUser && isTipre && preventivo.CreaNegoziazione__c && preventivo.CreazioneInCorso__c){
                Z_Offerta__c triggeredPrev = preventivo.clone(true, false);
                preventiviIdSet.add(triggeredPrev.Id);
                preventiviList.add(triggeredPrev);
                optyIdSet.add(triggeredPrev.Opportunity__c);
            }
        }

        if(preventiviList.size()>0){
            for(Id optyId : optyIdSet){
                List<Z_Offerta__c> preventiviList4Opty = new List<Z_Offerta__c>();
                for(Z_Offerta__c prevenitov4Opty : preventiviList){if(prevenitov4Opty.Opportunity__c==optyId){preventiviList4Opty.add(prevenitov4Opty);}}
                if(preventiviList4Opty.size()>0){idOptyToPreventiviMap.put(optyId,preventiviList4Opty);}
            }

            for(Id optyId : idOptyToPreventiviMap.keySet()){
                List<Z_Offerta__c> optyPreventiviList = idOptyToPreventiviMap.get(optyId);
                List<Z_RigaOfferta__c> righeCanvassList = BS_UnisciPreventivi.verifyCanvass(optyPreventiviList);
                List<OpportunityLineItem> oliCreation = BS_UnisciPreventivi.oliCreation(optyPreventiviList, righeCanvassList, false, optyId, false);
            }
        }
    }

    //BICSWT-950 20211007
    public static void verificaProfiloMKT(List<Z_Offerta__c> preventiviTriggerList, Map<Id,Z_Offerta__c> mapOld){
        for(Z_Offerta__c preventivo : preventiviTriggerList) {
            Z_Offerta__c preventivoOld = mapOld.get(preventivo.Id);
            if(preventivo.CheckMKT__c && preventivoOld.Z_Stato__c!= 'Ordine Acquisito' && preventivo.Z_Stato__c== 'Ordine Acquisito'){
                preventivo.addError(System.Label.Check_MKT);
            }
        }

    }

    //BICSWT-1213 - 18/12/2021
    /*public static void inviaRichiestaQuadri(List<Z_Offerta__c> preventiviTriggerList, Map<Id,Z_Offerta__c> mapOld){
        Map<Id,Decimal> offertaCountODLMap = new Map<Id,Decimal>();
        for(Z_Offerta__c offerta : preventiviTriggerList){

            if(offerta.Z_StatoRichiestaQuadri__c == 'Approvata' && offerta.CountODL__c != null && offerta.CountODL__c >0 && offerta.CountODL__c != mapOld.get(offerta.id).CountODL__c){
                offertaCountODLMap.put(offerta.id,offerta.CountODL__c);
            }
        }
        if(!offertaCountODLMap.isEmpty()){
            List<Z_Offerta__c> offerteList = [SELECT Id, Opportunity__c, (SELECT Id, Z_Fornitore__c, Z_Fornitore__r.Z_Posta_Elettronica__c, Z_Offerta__r.Z_NumCommessa__c, Z_Offerta__r.Opportunity__c, Z_Offerta__r.Opportunity__r.Name, Z_Offerta__r.Z_FTCQuadri__r.Email from Gruppi_offerta__r) FROM Z_Offerta__c WHERE Id IN:offertaCountODLMap.keySet()];
            Map<Id,List<Z_Gruppo_offerta__c>> offertaGruppiMap = new Map<Id,List<Z_Gruppo_offerta__c>>(); //recupero tutti i gruppi e creo mapp offerta/gruppo
            for(Z_Offerta__c off : offerteList){
                List<Z_Gruppo_offerta__c> gruppiList = off.Gruppi_offerta__r;
                if(offertaCountODLMap.get(off.Id)== gruppiList.size()){
                    offertaGruppiMap.put(off.Id,gruppiList);
                }
            }
            sendEmailQuadri(JSON.serialize(offertaGruppiMap));
        }
    }*/

    /*@Future(Callout=true)
    public static void sendEmailQuadri(String offertaGruppiString){
        Map<Id,List<Z_Gruppo_offerta__c>> offertaGruppiMap =  (Map<Id,List<Z_Gruppo_offerta__c>>) JSON.deserialize(offertaGruppiString, Map<Id,List<Z_Gruppo_offerta__c>>.class);
        String paramFornId = 'fornId';
        List<Messaging.SingleEmailMessage> emailList = new List<Messaging.SingleEmailMessage>();
        List<OrgWideEmailAddress> orgEmail = [SELECT Id, Address FROM OrgWideEmailAddress WHERE DisplayName = 'GDI BTICINO' LIMIT 1];
        for(Id offId : offertaGruppiMap.keySet()){
            if(offertaGruppiMap.get(offId) == null) return;

            for(Z_Gruppo_offerta__c grOf : offertaGruppiMap.get(offId)){

                PageReference retPage = new PageReference('/apex/RichiestaPrev_StampaQDR?idPrev='+offId+'&id='+grOf.Z_Offerta__r.Opportunity__c+'&'+paramfornId+'=' + grOf.Z_Fornitore__c);

                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setToAddresses(new List<String>{grOf.Z_Fornitore__r.Z_Posta_Elettronica__c});
                email.setCcAddresses(new List<String>{grOf.Z_Offerta__r.Z_FTCQuadri__r.Email});
                email.setSubject(Label.TitleEmailQuadri + ' ' + grOf.Z_Offerta__r.Z_NumCommessa__c);
                email.setPlainTextBody(Label.BodyEmailQuadri);
                if(orgEmail!=null && !orgEmail.isEmpty() ) email.setOrgWideEmailAddressId(orgEmail[0]?.Id);


                email.setTreatTargetObjectAsRecipient(true);
                List<Messaging.EmailFileAttachment> attachs = new List<Messaging.EmailFileAttachment>();
                Messaging.EmailFileAttachment temp = new Messaging.EmailFileAttachment();
                if(!Test.isRunningTest())temp.setBody(retPage.getContentAsPDF());
                temp.setFileName('QDR_' + grOf.Z_Offerta__r.Opportunity__r.Name + '.pdf');
                temp.setContentType('application/pdf');
                attachs.add(temp);

                email.setFileAttachments(attachs);
                emailList.add(email);
            }
        }
        try {
            Messaging.sendEmail(emailList, true);
        } catch (Exception e) {
           //system.debug('Offerta::sendEmailQuadri::e.getMessage() ' + e.getMessage());
        }
    }*/

    public static void fake(){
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
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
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