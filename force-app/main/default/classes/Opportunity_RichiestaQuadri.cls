public with sharing class Opportunity_RichiestaQuadri {

    public String idPrevFromPage {get; set;}
    public String selOffId {get; set;}
    public Boolean error {get; set;}
    public String codiceCliente	{get; set;}
    public String codiceSede {get; set;}
    public static String noSel {get; set;}

    public String fromEmailTemplate {get; set;}

    public Z_Offerta__c off {get; set;}
    public Z_Offerta__c tmpOff {get; set;}
    public Z_Offerta__c tmpOffStatoQuadri	{get; set;}
    public Offerta__c offCs	{get; set;}
    public User usFTCQuadri	{get; set;}
    public User usFTC	{get; set;}
    public Account tmpIntestCli	{get; set;}
    public Account tmpAccGGVD {get; set;}

    public List<Z_Gruppo_offerta__c> listGrpOff		{get; set;}
    public List<Z_Gruppo_offerta__c> tmpListGrpOff	{get; set;}

    String grpOffGGTotaleField = sObjectType.Z_Gruppo_offerta__c.Fields.Z_TotaleGGFinale__c.getName();

    ApexPages.StandardController stdCtrl;
    public SObject sobj;
    public Id objId;
    public Boolean checkFornitore;
    public Double maxPrezzoAquistoForn;
    Boolean isRichPrev;
    Boolean isFakeApproval;

    public set<Id> IdFornitori;
    public List<Z_Offerta__c> listOff {get; set;} //BICSWT-669 : LATRAP //20191029
    public List<SelectOption> optionsSelectPrevs {get; set;} //BICSWT-669 : LATRAP //20191029
    public Boolean retrieveOfferta {get; set;}
    public Boolean skipRequired {get; set;}
    public Boolean approvalPermission  {get; set;}

    public Boolean trasportoBticino  {get; set;}

    public Boolean bDisableAll {get;set;} // BICSWT-1099 18-03-2021

    public Opportunity_RichiestaQuadri(ApexPages.StandardController stdCtrl){
        trasportoBticino = false;
        offCs = Offerta__c.getInstance();
        approvalPermission = offCs.Z_ApprRichiestaQuadri__c;
        system.debug('latrap offCs ' + offCs);
        sobj 			= stdCtrl.getRecord();
        objId	 		= stdCtrl.getId();
        this.stdCtrl	= stdCtrl;
        retrieveOfferta = false;
        isRichPrev = true;
        error = false;
        checkFornitore = false;
        bDisableAll = false; // BICSWT-1099 18-03-2021
        noSel = '-1';

        idPrevFromPage = ApexPages.currentPage().getParameters().get('selOffId');
        system.debug(' latrap Debug 4 new link idPrevFromPage ' + idPrevFromPage);
        if(String.isNotBlank(idPrevFromPage)) {
            selOffId = idPrevFromPage;
        } else {
            selOffId = noSel;
        }


        skipRequired = false;
        system.debug('call checkOfferta 1');
        optionsSelectPrevs = new List<SelectOption>();
        checkOfferta(false);

        if(String.isNotBlank(idPrevFromPage)){
            selOffId = idPrevFromPage;
            retrieveOfferta = true;
            checkOfferta(true);
            //next();
        }


    }


    public void getItems( List<Z_Offerta__c> listOff ) {
        optionsSelectPrevs = new List<SelectOption>();

        for(Z_Offerta__c prev: listOff){
            if(String.isNotBlank(idPrevFromPage)){
                if(idPrevFromPage==prev.Id){
                    optionsSelectPrevs.add(new SelectOption(idPrevFromPage,prev.Z_NomeUnivoco__c));
                }
            } else {
                optionsSelectPrevs.add(new SelectOption(prev.Id,prev.Z_NomeUnivoco__c));
            }



        }
    }

    public void setPrev(){

        retrieveOfferta = true;
        checkOfferta(true);

    }

    public void  setRequiredInApex() {
        skipRequired = false;


    }

    public void popolaTrasporto(){
        if(trasportoBticino){
            off.Z_TrasportoDa__c = 'BTICINO';
        } else {
            Integer countFornitori = 0;
            String fornitoreName = '';
            for(AggregateResult ar: [select Z_Fornitore__c, Z_Fornitore__r.Name namef
                from Z_Gruppo_offerta__c
                where Z_Offerta__c=:off.Id AND Z_Fornitore__c!=null
                group by Z_Fornitore__c, Z_Fornitore__r.Name]){
                countFornitori++;
                fornitoreName = (String)ar.get('namef');
            }
            if(countFornitori==1){
                off.Z_TrasportoDa__c = fornitoreName;
            } else {
                off.Z_TrasportoDa__c = 'QDR';
            }
         }
    }


    public Boolean checkOfferta(Boolean check){
        List<Z_Offerta__c> listOff = getOfferta();

        if(!listOff.isEmpty() && !check){
            selOffId = listOff[0].Id;
            // START BICSWT-1099 18-03-2021
            if(listOff[0].Opportunity__r.OliCreationInProgress__c){
                bDisableAll = true;
                systemMessage.messageWarning(System.Label.NegoziazioneInCorso);
            }
            if(listOff[0].Opportunity__r.OLIProcessesByBatchUpdSC__c>0){
                bDisableAll = true;
                systemMessage.messageWarning(System.Label.ScontiInCorso);
            }
            // END BICSWT-1099 18-03-2021

            //START BICSWT-1223: 22/10/2021
            if(listOff[0].Opportunity__r.Stato__c=='Gara' && (listOff[0].Opportunity__r.RecordTypeDevName__c).contains('Lavoro')){
                bDisableAll = true;
                systemMessage.messageWarning(System.Label.No_Richiesta_Quadri_Gara);
            }
            //end  BICSWT-1223: 22/10/2021
            getItems(getOfferta());
        }

        system.debug('latrap myofferta selOffId ' + selOffId);

        Z_Offerta__c tmpOffSel = null;

        Map<String,Z_Offerta__c> mapOff18 = new Map<String, Z_Offerta__c>(listOff);
        Map<String,Z_Offerta__c> mapOff = new Map<String, Z_Offerta__c>();

        for (String idPrev : mapOff18.keySet()){
            mapOff.put(idPrev,mapOff18.get(idPrev));
            mapOff.put(idPrev.substring(0,15),mapOff18.get(idPrev));
        }




        system.debug('latrap myofferta mapOff ' + mapOff);


        if(mapOff.containsKey(selOffId)){
            tmpOffSel = mapOff.get(selOffId);
        }
        error = false;
        system.debug('____________________latrap myofferta tmpOffSel' + tmpOffSel);

        if(!listOff.isEmpty() && tmpOffSel!=null){
            if(!check || retrieveOfferta){
                off = tmpOffSel;

                system.debug('latrap debug cs ' + offCs);
                if(offCs!=null){
                    off.Z_Esecutore__c	= offCs.Z_EsecutoreQuadro__c;
                    off.Z_Codice__c 	= offCs.Z_CodEsecutore__c;
                }
                tmpOffStatoQuadri = [SELECT Id, Z_StatoRichiestaQuadri__c FROM Z_Offerta__c WHERE id=:off.Id];
                checkStatoRichiestaQuadri(tmpOffStatoQuadri);

                if(off.Z_IntestCliente__c==null){

                    off.Z_IntestCliente__c=off.Opportunity__r.AccountId;
                    tmpIntestCli = new Account();
                    tmpIntestCli.Name= off.Opportunity__r.Account.Name;
                    tmpIntestCli.Z_Posta_Elettronica__c = off.Opportunity__r.Account.Z_Posta_Elettronica__c;
                    tmpIntestCli.BillingStreet = off.Opportunity__r.Account.BillingStreet;
                    tmpIntestCli.BillingPostalCode = off.Opportunity__r.Account.BillingPostalCode;
                    tmpIntestCli.BillingCity = off.Opportunity__r.Account.BillingCity;
                    tmpIntestCli.BillingState = off.Opportunity__r.Account.BillingState;
                }
                else{
                    tmpIntestCli = new Account();
                    tmpIntestCli.Name = off.Z_IntestCliente__r.Name;
                    tmpIntestCli.BillingStreet = off.Z_IntestCliente__r.BillingStreet;
                    tmpIntestCli.BillingPostalCode = off.Z_IntestCliente__r.BillingPostalCode;
                    tmpIntestCli.BillingCity = off.Z_IntestCliente__r.BillingCity;
                    tmpIntestCli.BillingState = off.Z_IntestCliente__r.BillingState;
                }

                String[] codClienteSede;
                if(off.Z_Cliente_GGVD__c!=null){
                    tmpAccGGVD = new Account(Name= off.Z_Cliente_GGVD__r.Name, BillingCity= off.Z_Cliente_GGVD__r.BillingCity);

                    off.Z_Fax_GGVD__c 	= off.Z_Fax_GGVD__c!=null? off.Z_Fax_GGVD__c : off.Z_Cliente_GGVD__r.Fax;
                    off.Z_Email_GGVD__c	= off.Z_Email_GGVD__c!=null? off.Z_Email_GGVD__c : off.Z_Cliente_GGVD__r.Z_Posta_Elettronica__c;

                    codClienteSede 	= off.Z_Cliente_GGVD__r.Z_IdCliente__c.split('-');
                    codiceCliente 	= codClienteSede[0];
                    codiceSede		= codClienteSede[1];
                }
                else{
                    tmpAccGGVD = null;
                }
                off.Z_DescrLavoro__c = off.Z_DescrLavoro__c!=null? off.Z_DescrLavoro__c : off.Opportunity__r.Description;

                //BICSWT-778 campi sbiancati
                /*off.Z_TrasportoIndirizzo__c = off.Z_TrasportoIndirizzo__c!=null? off.Z_TrasportoIndirizzo__c : '';
                off.Z_TrasportoCap__c = off.Z_TrasportoCap__c!=null? off.Z_TrasportoCap__c : '';
                off.Z_TrasportoCitta__c = off.Z_TrasportoCitta__c!=null? off.Z_TrasportoCitta__c : '';
                off.Z_TrasportoProvincia__c = off.Z_TrasportoProvincia__c!=null? off.Z_TrasportoProvincia__c : '';*/




                        Integer countFornitori = 0;
                String fornitoreName = '';
                for(AggregateResult ar: [select Z_Fornitore__c, Z_Fornitore__r.Name namef
                from Z_Gruppo_offerta__c
                where Z_Offerta__c=:selOffId AND Z_Fornitore__c!=null
                group by Z_Fornitore__c, Z_Fornitore__r.Name]){
                    countFornitori++;
                    fornitoreName = (String)ar.get('namef');
                }
                if(countFornitori!=1){
                    fornitoreName =  'QDR';
                }


                off.Z_TrasportoDa__c = off.Z_TrasportoDa__c!=null? off.Z_TrasportoDa__c : fornitoreName;

                RichQuadriIndTrasporto(off);
                system.debug('sono qui 1 ' +off.name);
                checkGruppiOfferta(off, check);
                system.debug('latrap myofferta ' + off.name);
            }
            else{
                tmpOff = tmpOffSel;
                checkStatoRichiestaQuadri(tmpOff);
                system.debug('sono qui 2' +tmpOff.name);
                checkGruppiOfferta(tmpOff, check);
            }
        }
        else{
            if(listOff.isEmpty()){SystemMessage.messageWarning('Non sono disponibili '+sObjectType.Z_Offerta__c.getLabelPlural() + ' di tipo ['+Cost.RP_SISTEMA_QUADRI+']');}
            error = true;off = new Z_Offerta__c();
        }
        retrieveOfferta = false;
       // setRequired();
        return !error;
    }



    public List<Z_Offerta__c> getOfferta(){

        List<String> listStatusRP = new List<String>{Cost.RP_STAGE_ORDACQ,Cost.RP_STAGE_ACCETTATA_NOTRATT,Cost.RP_STAGE_APPROVATA,Cost.RP_STAGE_PERSA};
            List<String> statusOff = new List<String>{ Cost.OFFERTA_STAGE_InOfferta,Cost.OFFERTA_STAGE_ORDACQ,Cost.OFFERTA_STAGE_ACCRICHVAR};
                List<String> statoRichiestaQDROff = new List<String>{Cost.OFFERTAQDR_INAPPROVAZIONE,Cost.OFFERTAQDR_DAINVIARE};
                Set<String> tipoOff = new Set<String>{Cost.RP_SISTEMA_QUADRI};
                    String sQuery = 'select id,Name, Z_Preventivista__c, Z_TrasportoCAP__c,Z_TrasportoCitta__c,Z_Codice__c, Z_Esecutore__c,Z_Progettista__c, Z_Prezzo_Minimo__c, Z_StatoRichiestaQuadri__c,'+
                    '	Z_DataOrdine__c, Z_DataConsegna__c, Z_DescrLavoro__c, Z_Email_GGVD__c, Z_EmailCertSchemi__c,Z_Fax_GGVD__c,Z_FTCQuadri__c,'+
                    '	Z_TrasportoIndirizzo__c, Z_NumOrdine_GGVD__c, Z_NoteFTC__c, Z_PersonaContatto__c,Z_TrasportoProvincia__c, Z_RiferimentoTecnico__c,'+
                    '	Z_TelefonoRifTec__c, Z_TrasportoTelefono__c, Z_TrasportoTipo__c, Z_TrasportoDa__c, Z_NumCommessa__c,Z_ConsegnaPresso__c,'+
                    '	Z_IntestDichConf__c, Z_NomeIntest__c, Z_IndirizzoIntest__c ,Z_CAPIntest__c, Z_CittaIntest__c, Z_ProvIntest__c,'+
                    '	Z_IntestCliente__c,Z_IntestCliente__r.Name, Z_IntestCliente__r.Z_Posta_Elettronica__c, Z_IntestCliente__r.BillingStreet,'+
                    '	Z_IntestCliente__r.BillingPostalCode, Z_IntestCliente__r.BillingCity, Z_IntestCliente__r.BillingState, Z_NomeUnivoco__c,'+
                    '	Opportunity__c, Opportunity__r.OwnerId, Opportunity__r.Description,'+/* // BICSWITCHON aggiungere HW Opportunity__r.Vendita_Diretta__c,*/
                    '	Opportunity__r.Cantiere_via__c, Opportunity__r.Cantiere_CAP__c, Opportunity__r.Cantiere_citta__c,'+
                    '	Opportunity__r.Cantiere_provincia__c, Opportunity__r.Name,'+
                    '	Opportunity__r.Account.Name, Opportunity__r.Account.Z_Posta_Elettronica__c,'+
                    '	Opportunity__r.Account.Fax, Opportunity__r.Account.Phone, Opportunity__r.Account.BillingStreet,'+
                    '	Opportunity__r.Account.Z_IdCliente__c, Opportunity__r.Account.BillingCity,'+
                    '	Opportunity__r.Account.BillingPostalCode, Opportunity__r.Account.BillingState,'+
                            '   Opportunity__r.OliCreationInProgress__c,Opportunity__r.OLIProcessesByBatchUpdSC__c,'+// BICSWT-1099 18-03-2021
                            '   Opportunity__r.Stato__c,Opportunity__r.RecordTypeDevName__c,'+// BICSWT-1223: 22/10/2021

                    //'	Z_Richiesta_Preventivo__r.Z_GG_Riferimento__c, Z_Richiesta_Preventivo__r.Z_GG_Riferimento__r.Name,'+
                    //'	Z_Richiesta_Preventivo__r.Z_GG_Riferimento__r.Z_Posta_Elettronica__c,Z_Richiesta_Preventivo__r.Z_GG_Riferimento__r.Fax,'+
                    //'	Z_Richiesta_Preventivo__r.Z_GG_Riferimento__r.Z_IDCliente__c, Z_Richiesta_Preventivo__r.Z_GG_Riferimento__r.BillingCity,'+
                    '	Z_Cliente_GGVD__c, Z_Cliente_GGVD__r.Name, Z_Cliente_GGVD__r.Z_Posta_Elettronica__c, Z_Cliente_GGVD__r.Fax,'+
                    '	Z_Cliente_GGVD__r.Z_IDCliente__c, Z_Cliente_GGVD__r.BillingCity	'+
                    ' from Z_Offerta__c'+
                    ' where Opportunity__c =:objId'+
                            //'   and Z_StatoRichiestaQuadri__c IN :statoRichiestaQDROff'+
                    '	 and Z_Stato__c in :statusOff'+
                    '	 and Z_Tipo__c IN :tipoOff';


        List<Z_Offerta__c> listOff = Database.query(sQuery);
        isRichPrev = true;
        return listOff;
    }
    public void checkStatoRichiestaQuadri(Z_Offerta__c offRQ){

        if(
            offRQ.Z_StatoRichiestaQuadri__c!=Cost.OFFERTA_RICHIESTAQUADRI_DAINVIARE &&
            offRQ.Z_StatoRichiestaQuadri__c!=Cost.OFFERTA_RICHIESTAQUADRI_RIFIUTATA &&
            offRQ.Z_StatoRichiestaQuadri__c!=Cost.OFFERTA_RICHIESTAQUADRI_RICH_CORSO &&
            offRQ.Z_StatoRichiestaQuadri__c!=Cost.OFFERTA_RICHIESTAQUADRI_APPROVATA &&
            !offCs.Z_ApprRichiestaQuadri__c
        ){
            error = true;
            SystemMessage.messageWarning('E\' possibile operare solo quando lo stato della richiesta corrisponde a ['+
                                         Cost.OFFERTA_RICHIESTAQUADRI_DAINVIARE+'], ['+ Cost.OFFERTA_RICHIESTAQUADRI_RIFIUTATA+'], ['+
                                         Cost.OFFERTA_RICHIESTAQUADRI_RICH_CORSO+'], ['+Cost.OFFERTA_RICHIESTAQUADRI_APPROVATA +
                                         ']. Stato richiesta attuale: ['+offRQ.Z_StatoRichiestaQuadri__c+']');
        }
    }

    Boolean checkGruppiOfferta(Z_Offerta__c off, boolean check){

        Id offId = off.Id;
        system.debug('latrap gruppiiiiiiiiii ' + off.Id);
        Boolean containsGGTotaleFin = false;
        String queryFS = 'select id ';
        String tmpFieldName;
        for(Schema.FieldSetMember fsMemb: SObjectType.Z_Gruppo_offerta__c.FieldSets.Modulo_Quadri.getFields()){
            tmpFieldName = fsMemb.getFieldPath();
            queryFS+=', '+tmpFieldName;
            if(!containsGGTotaleFin && grpOffGGTotaleField==tmpFieldName){
                containsGGTotaleFin = true;
            }
        }

        for(Schema.FieldSetMember fsMemb: SObjectType.Z_Gruppo_offerta__c.FieldSets.Modulo_Quadri_Approvazione.getFields()){
            queryFS+=', '+fsMemb.getFieldPath();
        }

        Boolean isInAppr 	= (!check?tmpOffStatoQuadri.Z_StatoRichiestaQuadri__c==Cost.OFFERTA_RICHIESTAQUADRI_INAPPROVAZ : off.Z_StatoRichiestaQuadri__c==Cost.OFFERTA_RICHIESTAQUADRI_INAPPROVAZ);
        Boolean isInCorso 	= (!check?tmpOffStatoQuadri.Z_StatoRichiestaQuadri__c==Cost.OFFERTA_RICHIESTAQUADRI_INAPPROVAZ : off.Z_StatoRichiestaQuadri__c==Cost.OFFERTA_RICHIESTAQUADRI_RICH_CORSO);

        queryFS += ' from Z_Gruppo_offerta__c '+
            'where Z_QuadroMontatoCablato__c=true and Z_Offerta__c=:offId '+
            ' and Z_Inviato__c=false '+(isInAppr? ' and Z_DaInviare__c=true ':'')+' for update';

        List<Z_Gruppo_offerta__c> currListGrpOff = Database.query(queryFS);

        IdFornitori = new set<Id>();
        for(Z_Gruppo_offerta__c grpOff: currListGrpOff){
            if(containsGGTotaleFin){grpOff.Z_TotaleGGFinale__c = (grpOff.Z_TotaleGGFinale__c!=null? grpOff.Z_TotaleGGFinale__c : grpOff.Z_Totale_GG_Commerciale__c);}
            if(!isInAppr && !isInCorso){grpOff.Z_DaInviare__c = true;}
            if(grpOff.Z_Fornitore__c != null && !IdFornitori.contains(grpOff.Z_Fornitore__c)){IdFornitori.add(grpOff.Z_Fornitore__c);}   
            if(grpOff.Z_CostoTrasportoQDR__c == null && grpOff.Z_CostoTrasporto__c != null){grpOff.Z_CostoTrasportoQDR__c = grpOff.Z_CostoTrasporto__c;}   
            if(grpOff.Z_CostoMatConsumoQDR__c == null && grpOff.Z_CostoMatConsumo__c != null){grpOff.Z_CostoMatConsumoQDR__c = grpOff.Z_CostoMatConsumo__c;}   
            if(grpOff.Z_CostoACQExtraQDR__c == null && grpOff.Z_ValoreACQExtra__c != null){grpOff.Z_CostoACQExtraQDR__c = grpOff.Z_ValoreACQExtra__c;}
            if(grpOff.Z_OreMDOExtraQDR__c == null && grpOff.Z_OreMDOExtra__c != null){grpOff.Z_OreMDOExtraQDR__c = grpOff.Z_OreMDOExtra__c;}   
        }

        if(!check || retrieveOfferta){
            system.debug('$$$ sostituzione');
            listGrpOff = null;
            listGrpOff = currListGrpOff;

        }
        else{
            tmpListGrpOff = currListGrpOff;
        }


        if(currListGrpOff.isEmpty()){error = true;SystemMessage.messageWarning('Non sono presenti '+ sObjectType.Z_Gruppo_offerta__c.getLabelPlural()+' definiti come "'+ Z_Gruppo_offerta__c.Z_QuadroMontatoCablato__c.getDescribe().getLabel()+'"');}
        else{

            usFTC = [SELECT Id, Z_CodiceFTCeSic__c FROM User WHERE Id=:off.Opportunity__r.OwnerId];

            if(off.Z_FTCQuadri__c==null)
                if(!String.valueOf(off.Opportunity__r.OwnerId).startsWith('00G'))
                off.Z_FTCQuadri__c = usFTC.Id;

            usFTCQuadri =  [SELECT Id, Z_CodiceFTCeSic__c	FROM User WHERE Id=: off.Z_FTCQuadri__c];

        }

        system.debug('mia lista ' + listGrpOff);
        return !error;
    }
    public static void RichQuadriIndTrasporto(Z_Offerta__c off){
        RichPrevCost__c rpCS = RichPrevCost__c.getInstance();
        off.Z_TrasportoCap__c 		= (off.Z_TrasportoCap__c==rpCS.Z_NotDefined__c? '': off.Z_TrasportoCap__c);
        off.Z_TrasportoCitta__c 	= (off.Z_TrasportoCitta__c==rpCS.Z_NotDefined__c? '': off.Z_TrasportoCitta__c);
        off.Z_TrasportoProvincia__c = (off.Z_TrasportoProvincia__c==rpCS.Z_NotDefined__c? '': off.Z_TrasportoProvincia__c);
    }



    public PageReference next(){

        if(!verifiedFields())
            return null;

        return new PageReference('/apex/Opportunity_RichiestaQuadriTecnica');
    }
    public PageReference quickSave(){

        if(!verifiedFields())
            return null;
        return salvaTutto(true);
    }
    PageReference salvaTutto(boolean isQuickSave){
        PageReference retPage;
        Savepoint sp;
        try{
            system.debug('call checkOfferta 2');
            if(checkOfferta(true)){
                ricalcoloFormule();
                sp = Database.setSavepoint();
                if(!checkGG()) return null; //MRicotta BICSWT-1144
                for(Z_Gruppo_offerta__c gruppo: listGrpOff){
                    if(checkFornitore && gruppo.Z_Qdr__c && gruppo.Z_Fornitore__c == null){
                        SystemMessage.messageError('Se il gruppo è Qdr, è necessario inserire il fornitore');
                        return null;
                    }

                    maxPrezzoAquistoForn = gruppo.Z_PrezzoAcqForn__c;
                    if(checkFornitore && gruppo.Z_Qdr__c && gruppo.Z_PrezzoAcqFornitoreQDR__c > maxPrezzoAquistoForn){
                        SystemMessage.messageError('Il prezzo acquisto Fornitore supera il massimo consentito');
                        return null;
                    }

                    if(checkFornitore){
                        if(gruppo.Z_QDR__c && gruppo.Z_PrezzoAcqFornitoreQDR__c == null){gruppo.Z_PrezzoAcqFornitoreQDR__c = gruppo.Z_PrezzoAcqForn__c;}
                        else if(!gruppo.Z_QDR__c){
                            gruppo.Z_PrezzoAcqFornitoreQDR__c 	= null;
                            gruppo.Z_Fornitore__c 				= null;
                            gruppo.Z_CostoACQExtraQDR__c		= null;
                            gruppo.Z_CostoMatConsumoQDR__c		= null;
                            gruppo.Z_CostoTrasportoQDR__c		= null;
                            gruppo.Z_RicaricaQDR__c				= null;
                            gruppo.Z_OreMDOExtraQDR__c			= null;
                        }
                    }

                }

                WithoutSharing_Utilities.updateGruppiOfferta(listGrpOff);
                VariabiliStatiche.runSalvaRichQuadriCorso = true;

                WithoutSharing_Utilities.updateOfferta(off);

                if(!isQuickSave){retPage = stdCtrl.view();}
                else{

                    listGrpOff=null;
                    system.debug('sono qui 3 ' +off.name);
                    checkGruppiOfferta(off, false);
                }
            }//primo if
        }
        catch(Exception e){ SystemMessage.messageError(e);if(sp!=null){Database.rollback(sp);}}

        return retPage;
    }
    void ricalcoloFormule(){
        Map<Id, Z_Gruppo_offerta__c> mapGrpOff = new Map<Id, Z_Gruppo_offerta__c>(listGrpOff);
        for(Z_Gruppo_offerta__c grup: listGrpOff){
            grup.recalculateFormulas();
        }
    }

    public Boolean verifiedFields(){
        Boolean returnValue = true;
        if(off.Z_NumCommessa__c==null  && approvalPermission && tmpOffStatoQuadri.Z_StatoRichiestaQuadri__c=='In Approvazione'){
            SystemMessage.messageError('Numero commessa è un campo obbligatorio');

            returnValue = false;
        }

        if(off.Z_Cliente_GGVD__c==null ){
            SystemMessage.messageError('Cliente GG o VD è un campo obbligatorio');
            returnValue = false;
        }

        if(off.Z_DataConsegna__c==null){
            SystemMessage.messageError('Data richiesta di consegna è un campo obbligatorio');
            returnValue = false;
        }

        if(off.Z_DataConsegna__c<=Date.today()){
            SystemMessage.messageError('Data richiesta di consegna deve essere nel futuro');
            returnValue = false;
        }

        if(off.Z_DataOrdine__c!= null && String.isBlank(off.Z_NumOrdine_GGVD__c)){
            SystemMessage.messageError('Il numero ordine è obbligatorio se si inserisce la data di ordine ');
            returnValue = false;
        }

        return returnValue;
    }

    public PageReference save(){

        if(!verifiedFields())
            return null;


        return salvaTutto(false);
    }
    public PageReference approva(){
        return closeApprovalRequest('Approve');
    }
    public PageReference rifiuta(){
        return closeApprovalRequest('Reject');
    }
    PageReference closeApprovalRequest(String action){
        PageReference retPage;
        Savepoint sp;
        Boolean isFakeApproval = false;

        try{
            sp = Database.setSavepoint();
            WithoutSharing_Utilities.updateGruppiOfferta(listGrpOff);
            WithoutSharing_Utilities.updateOfferta(off);
            List<ProcessInstanceWorkitem> listPiw = [SELECT Id FROM ProcessInstanceWorkitem WHERE ProcessInstance.TargetObjectId = :off.Id];

            if(!listPiw.isEmpty()){
                Z_Offerta__c tmpOffAppDenyStatoQuadri = [SELECT Id, Z_StatoRichiestaQuadri__c FROM Z_Offerta__c WHERE Id=:off.Id];
                if(tmpOffAppDenyStatoQuadri.Z_StatoRichiestaQuadri__c==Cost.OFFERTA_RICHIESTAQUADRI_INAPPROVAZ){
                    Approval.ProcessWorkitemRequest pwr = new Approval.ProcessWorkitemRequest();
                    pwr.setAction(action);
                    pwr.setWorkitemId(listPiw[0].Id);
                    Approval.process(pwr);
                    retPage = new PageReference('/'+off.Id);
                }
                else throwFakeException('Il processo di approvazione non riguarda la richiesta quadri');
            }
            else{throwFakeException('La richiesta quadri non risulta in approvazione.');}
        }
        catch(Exception e){
            if(sp!=null && !isFakeApproval){ Database.rollback(sp);}
            SystemMessage.messageError(e);
        }
        return retPage;
    }
    Boolean throwFakeException(String msg){
        isFakeApproval = true;
        throw new MyException(msg);
    }
    public void reloadFTCQuadri(){
        if(off.Z_FTCQuadri__c!=null){
            List<User> listUs = [SELECT Id, Z_CodiceFTCeSic__c FROM User WHERE Id =:off.Z_FTCQuadri__c];
            usFTCQuadri =  listUs[0];
        }
    }
    public void reloadIntestatarioCliente(){
        if(off.Z_IntestCliente__c!=null){
            List<Account> listAcc = [SELECT Id,Name,Z_Posta_Elettronica__c,BillingStreet,BillingPostalCode, BillingCity, BillingState FROM Account WHERE Id=:off.Z_IntestCliente__c];
            tmpIntestCli = listAcc.isEmpty()? null : listAcc[0];
        }
        else{tmpIntestCli = null;}
    }
    public void copiaIntestCliente(){
        //if(off.Z_IntestCliente__c!=null){
            List<Account> listAcc = [SELECT Id,Name, Z_Posta_Elettronica__c, BillingStreet,BillingPostalCode,BillingCity,BillingState FROM Account WHERE Id=:off.Z_IntestCliente__c];
            if(listAcc.isEmpty()){
                off.Z_IntestDichConf__c = null;
                off.Z_NomeIntest__c = null;
                off.Z_IndirizzoIntest__c = null;
                off.Z_CAPIntest__c = null;
                off.Z_CittaIntest__c = null;
                off.Z_ProvIntest__c = null;
                off.Z_EmailCertSchemi__c = null;
            }
            else{
                Account tmpIntest = listAcc[0];
                off.Z_IntestDichConf__c = tmpIntest.Id;
                off.Z_NomeIntest__c = tmpIntest.Name;
                off.Z_IndirizzoIntest__c = tmpIntest.BillingStreet;
                off.Z_CAPIntest__c = tmpIntest.BillingPostalCode;
                off.Z_CittaIntest__c = tmpIntest.BillingCity;
                off.Z_ProvIntest__c = tmpIntest.BillingState;
                off.Z_EmailCertSchemi__c	= tmpIntest.Z_Posta_Elettronica__c;
            }
        //}
    }
    public void reloadIntestatario(){
        //if(off.Z_IntestDichConf__c!=null){
            List<Account> listAcc = [SELECT Id,Name,Z_Posta_Elettronica__c,BillingStreet,BillingPostalCode,BillingCity,BillingState FROM Account WHERE Id=:off.Z_IntestDichConf__c];
            if(listAcc.isEmpty()){
                off.Z_NomeIntest__c = null;
                off.Z_IndirizzoIntest__c = null;
                off.Z_CAPIntest__c = null;
                off.Z_CittaIntest__c = null;
                off.Z_ProvIntest__c = null;
                off.Z_EmailCertSchemi__c = null;
            }
            else{
                Account tmpIntest = listAcc[0];
                off.Z_NomeIntest__c = tmpIntest.Name;
                off.Z_IndirizzoIntest__c = tmpIntest.BillingStreet;
                off.Z_CAPIntest__c = tmpIntest.BillingPostalCode;
                off.Z_CittaIntest__c = tmpIntest.BillingCity;
                off.Z_ProvIntest__c = tmpIntest.BillingState;
                off.Z_EmailCertSchemi__c = tmpIntest.Z_Posta_Elettronica__c;
            }
        //}
    }
    public void reloadClienteGGVD(){
        String[] codClienteSede;

        if(off.Z_Cliente_GGVD__c!=null){

            List<Account> listAcc = [SELECT Id,Name,Z_Posta_Elettronica__c,BillingCity,Fax,Z_IdCliente__c,
                                    (SELECT Id FROM Relazione_Codice_Bic_Codice_Esic__r WHERE Z_Flag_Obsoleto_Esic__c = FALSE)//MRicotta BICSWT-1144
                                    FROM Account WHERE Id=:off.Z_Cliente_GGVD__c];

            if(listAcc.isEmpty()){tmpAccGGVD = null;}
            else if(listAcc[0].Relazione_Codice_Bic_Codice_Esic__r.isEmpty()){//MRicotta BICSWT-1144
                tmpAccGGVD = null;
                List<String> nameGG = new List<String>{listAcc[0].Name};
                String labelFormatted = String.format(Label.GGconCodiciBICESICobsoleti, nameGG);
                off.Z_Cliente_GGVD__c.addError(labelFormatted);
                off.Z_Cliente_GGVD__c = null;

            }
            else{
                tmpAccGGVD = listAcc[0];
                off.Z_Fax_GGVD__c 	= tmpAccGGVD.Fax;
                off.Z_Email_GGVD__c	= tmpAccGGVD.Z_Posta_Elettronica__c;
                codClienteSede 	= tmpAccGGVD.Z_IdCliente__c.split('-');
                codiceCliente 	= codClienteSede[0];
                codiceSede		= codClienteSede[1];
            }

        }
        else{
            tmpAccGGVD = null;
            off.Z_Fax_GGVD__c 	= null;
            off.Z_Email_GGVD__c	= null;
            codiceCliente 	= null;
            codiceSede		= null;
        }
    }
    public void updateAccFields(){
        ricalcoloFormule();
    }
    public PageReference back(){
      return new PageReference('/apex/Opportunity_RichiestaQuadri' + (off!=null?'?id='+objId: ''));
    }
    public PageReference quickSaveRichQuadriTecnica(){
      checkFornitore = true;
      return salvaTutto(true);
    }
    public PageReference saveRichQuadriTecnica(){
      checkFornitore = true;
      return salvaTutto(false);
    }
    public pageReference callApprove(){
    	PageReference retPage;
    	Savepoint sp;
    	try{
            system.debug('call checkOfferta 3');
    		if(checkOfferta(true) && !checkRequiredFieldsQuadri()){
    			sp = Database.setSavepoint();
    			for(Z_Gruppo_offerta__c gruppo: listGrpOff){
    				if(gruppo.Z_Qdr__c && gruppo.Z_Fornitore__c == null){
    					SystemMessage.messageError('Se il gruppo è Qdr, è necessario inserire il fornitore');
    					return null;
    				}
    			}
    			WithoutSharing_Utilities.updateGruppiOfferta(listGrpOff);
    			off.Z_FlagRichiestaQuadri__c = true;
                System.debug('callApprove ');
    			off.CoordinatoreUser__c = [SELECT Id, Z_Coordinatore__c FROM User WHERE Id = :UserInfo.getUserId()].Z_Coordinatore__c;//MRicotta BICSWT-1012
                System.debug('callApprove ' + off.CoordinatoreUser__c);

                VariabiliStatiche.runSalvaRichQuadriCorso = true;
    			WithoutSharing_Utilities.updateOfferta(off);

    			Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
    			req.setObjectId(off.Id);
    			Approval.process(req);
    			retPage = new PageReference('/'+off.Id);
    		}
    	}
    	catch(Exception e){
    		if(sp!=null){Database.rollback(sp);}
    		SystemMessage.messageError(e);
    	}
    	return retPage;
    }
    public Boolean checkRequiredFieldsQuadri(){
    	Boolean isRequired = false;
    	if(offCs.Z_ApprRichiestaQuadri__c && off.Z_StatoRichiestaQuadri__c == Cost.OFFERTA_RICHIESTAQUADRI_INAPPROVAZ){
    		sObject sObj;
    		List<String> listReqFields = new List<String>();
    		for(Schema.FieldSetMember fsMemb: SObjectType.Z_Gruppo_offerta__c.FieldSets.Modulo_Quadri.getFields()){
    			if(fsMemb.getRequired()){
    				listReqFields.add(fsMemb.getFieldPath());
    			}
    		}
    		Map<String, Schema.SObjectField> mapGrpFields = Schema.SObjectType.Z_Gruppo_offerta__c.fields.getMap();
    		for(Z_Gruppo_offerta__c grp: listGrpOff){
    			sObj = (SObject) grp;
    			for(String field: listReqFields){
    				if(sObj.get(field)==null){
    					sObj.addError('Sul quadro, immettere un valore nel campo '+mapGrpFields.get(field).getDescribe().getLabel());
    					isRequired = true;
    				}
    			}
    		}
    	}
    	return isRequired;
    }

    //MRicotta BICSWT-1144
    public Boolean checkGG(){
        if(off.Z_Cliente_GGVD__c!=null) {
            List<Account> listAcc = [
                    SELECT Id,Name,Z_Posta_Elettronica__c,BillingCity,Fax,Z_IdCliente__c, (SELECT Id FROM Relazione_Codice_Bic_Codice_Esic__r WHERE Z_Flag_Obsoleto_Esic__c = FALSE)
                    FROM Account
                    WHERE Id = :off.Z_Cliente_GGVD__c
            ];
            if (!listAcc.isEmpty() && listAcc[0].Relazione_Codice_Bic_Codice_Esic__r.isEmpty()) {
                tmpAccGGVD = null;
                List<String> nameGG = new List<String>{listAcc[0].Name};
                String labelFormatted = String.format(Label.GGconCodiciBICESICobsoleti, nameGG);
                off.Z_Cliente_GGVD__c = null;
                SystemMessage.messageError(labelFormatted);
                return false;
            }
        }
        return true;
    }

}