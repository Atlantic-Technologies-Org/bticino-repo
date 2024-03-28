public with sharing class PreventivoSistema_RegCodArt {

    ApexPages.StandardController stdCtrl;
    public Z_Gruppo_offerta__c grpAcc {get; set;}
    public Account  tmpAccRegCodArt {get; set;}
    public Z_OrdineBic__c ord {get; set;}
    public Z_OrdineServizio__c ods {get; set;}

    public List<SelectOption> listSO {get; set;}
    public List<custGrpOff> custListGrp {get; set;}

    public Enum SelOpt {Nessuno}

    public String codiceCliente {get; set;}
    public String codiceSede {get; set;}
    public Id prevSisId {get;set;}
    public String selCode {get; set;}
    public Boolean showInviaOrd {get; set;}
    public Boolean isError {get; set;}

    Boolean saveSuccess;
    Id accOrdId;

    List<String> listStatusNoCodReg  = new List<String>{Cost.OFFERTA_STAGE_CHIUSA_REVISIONE,Cost.OFFERTA_STAGE_RICH_REVISIONE,Cost.OFFERTA_STAGE_ANNULATA,Cost.OFFERTA_STAGE_NonPresentata,Cost.OFFERTA_STAGE_NonRealizzabile};

    public PreventivoSistema_RegCodArt(ApexPages.StandardController stdCtrl){
        showInviaOrd    = true;
        prevSisId       = stdCtrl.getId();
        this.stdCtrl    = stdCtrl;
        grpAcc          = new Z_Gruppo_offerta__c();
        ods             = new Z_OrdineServizio__c();
        ord             = new Z_OrdineBic__c();
        custListGrp     = new List<custGrpOff>();
        listSO          = new List<SelectOption>();

        initPicklistCod();
        loadRichPrev(true);
        reloadClienteRegCodArt();

    }
    public void initPicklistCod(){
        listSO.clear();
        listSo.add(new SelectOption(SelOpt.Nessuno.name(),'--Nessuno--'));
    }

    Boolean loadRichPrev(boolean loadGroups){
        //richPrev = [Select Id,Z_Stato__c, Z_Sistemi__c FROM Z_RichiestaPreventivo__c WHERE Id=: stdCtrl.getId()];

        Z_offerta__c prev = [select id, Z_Tipo__c from Z_offerta__c where id=: stdCtrl.getId()];


        if(loadGroups){
            Map<Id,custGrpOff> mapCustGrp = new Map<Id,custGrpOff>();
            custGrpOff tmpCustGrpOff;
            custListGrp.clear();


            List<Z_Gruppo_offerta__c> listGrOfferta = [SELECT Id, Name, Z_Offerta__r.Name, Z_Offerta__c, Z_ClienteRegCodArt__c, Z_CodArtReg__c, Z_ClienteRegCodArt__r.Name,
                                                        Z_GestioneLotti__c,Z_ArtAccess__c , Z_CodArtAccess__c, Z_QtaArtAcc__c, Z_Totale_GG_Commerciale__c,
                                                        Z_Offerta__r.Z_Stato__c,
                                                        (select Id, Z_PrezzoGGLotto1__c,Z_PrezzoGGLotto2__c,Z_PrezzoGGLotto3__c, Z_Prodotto__r.Z_ArticoloSpeciale__c,
                                                         CurrencyIsoCode, Z_Prezzo_GG_Commerciale__c, Z_Quantity__c
                                                         from Righe_Offerta__r
                                                        )
                                                       FROM Z_Gruppo_offerta__c
                                                       WHERE Z_Offerta__c=:prevSisId
                                                       //AND  Z_Offerta__r.Z_Richiesta_Preventivo__r.Z_Sistemi__c=:Cost.RP_SISTEMA_CEB
                                                       AND (Z_ClienteRegCodArt__c!=null or (Z_ClienteRegCodArt__c=null and Z_Offerta__r.Z_Stato__c not in :listStatusNoCodReg))];
                                                       //ORDER BY Z_Offerta__r.Name desc, Name];
            system.debug('loadRichPrev::listGrOfferta: '+listGrOfferta);
            for(Z_Gruppo_offerta__c grpOff: listGrOfferta){
                tmpCustGrpOff = new custGrpOff(grpOff);
                mapCustGrp.put(grpOff.Id, tmpCustGrpOff);
                custListGrp.add(tmpCustGrpOff);
            }

        }

        if(prev.Z_Tipo__c!=Cost.RP_SISTEMA_CEB ){

            isError = true;


       		SystemMessage.MessageError('Operazione disponibile quando '+
       									sObjectType.Z_offerta__c.Fields.Z_Tipo__c.getLabel()+'" è ['+Cost.RP_SISTEMA_CEB+']');

        }else{

            isError = false;
            SystemMessage.clearMessages();
        }

        //02/02/2017:ABorsani:aggiunta istruzione
		//showInviaOrd	= (richPrev.Z_Stato__c==Cost.RP_STAGE_ORDACQ || richPrev.Z_Stato__c==Cost.RP_STAGE_APPROVATA);

        return !isError;



        //isError = false;
        //return isError;
    }

    public void reloadClienteRegCodArt(){

        String[] codClienteSede;
        initPicklistCod();
        system.debug('reloadClienteRegCodArt::grpAcc.Z_ClienteRegCodArt__c: '+grpAcc.Z_ClienteRegCodArt__c);
        if(grpAcc.Z_ClienteRegCodArt__c!=null){

            List<Account> listAcc = [SELECT Id,Name, BillingCity, Z_IdCliente__c,
                                     (Select Z_Codice_Cliente_Esic__c From Relazione_Codice_Bic_Codice_Esic__r where Z_Flag_Obsoleto_Esic__c =false)
                                     FROM Account WHERE id=:grpAcc.Z_ClienteRegCodArt__c];

            system.debug('reloadClienteRegCodArt::listAcc: '+listAcc);
            isError = false;
            if(listAcc.isEmpty()){
                tmpAccRegCodArt = null;

            }
            else{
                tmpAccRegCodArt = listAcc[0];
                codClienteSede  = tmpAccRegCodArt.Z_IdCliente__c.split('-');
                codiceCliente   = codClienteSede[0];
                codiceSede      = codClienteSede[1];
                system.debug('reloadClienteRegCodArt::tmpAccRegCodArt: '+tmpAccRegCodArt);
                system.debug('reloadClienteRegCodArt::codClienteSede: '+codClienteSede+' - codiceCliente: '+codiceCliente+' - codiceSede: '+codiceSede);

                system.debug('reloadClienteRegCodArt::tmpAccRegCodArt.Relazione_Codice_Bic_Codice_Esic__r: '+tmpAccRegCodArt.Relazione_Codice_Bic_Codice_Esic__r);
                //Verifico la presenza del codice eSic per il cliente selezionato
                if(!tmpAccRegCodArt.Relazione_Codice_Bic_Codice_Esic__r.isEmpty()){
                    for(Z_Codice_Cliente_Bic_Esic__c ccbe: tmpAccRegCodArt.Relazione_Codice_Bic_Codice_Esic__r){
                        listSo.add(new SelectOption(ccbe.Z_Codice_Cliente_Esic__c,ccbe.Z_Codice_Cliente_Esic__c));
                    }
                }
                else{
                    isError = true;
                    SystemMessage.MessageWarning('Non e\' possibile completare l\'operazione perché NON sono disponibili "'+
                                                 sObjectType.Z_Codice_Cliente_Bic_Esic__c.getLabelPlural()+
                                                 '" per il cliente selezionato. Contattare l\'amministratore del sistema');
                }
            }
        }
        else{
            tmpAccRegCodArt = null;
            codiceCliente   = null;
            codiceSede      = null;
        }
    }
 Map<Id, Z_Gruppo_offerta__c> reloadGrpOff(boolean isForUpdate){

        String sistCEB = Cost.RP_SISTEMA_CEB;

        Map<Id, Z_Gruppo_offerta__c> mapGrpPrev = new Map<Id, Z_Gruppo_offerta__c>((List<Z_Gruppo_Offerta__c>)
                        Database.query('select id, Name, Z_Offerta__r.Name, Z_Offerta__c, Z_GestioneLotti__c, Z_ClienteRegCodArt__c, Z_CodArtReg__c,'+
                                                'Z_ClienteRegCodArt__r.Name, Z_Offerta__r.Z_Stato__c '+
                                       'from Z_Gruppo_offerta__c '+
                                        'where Z_Offerta__c=:prevSisId and '+
                                        'Z_Offerta__r.Z_tipo__c=:sistCEB and'+
                                        '(Z_ClienteRegCodArt__c!=null or (Z_ClienteRegCodArt__c=null and Z_Offerta__r.Z_Stato__c not in :listStatusNoCodReg))'+
                                        (isForUpdate?'for update ':''))
                    );
        return mapGrpPrev;
    }
    public void saveCodArt(){

        try{
            saveSuccess = true;
            system.debug('saveCodArt debug 0');
            if(loadRichPrev(false)){    //La richiesta preventivo è valida
                system.debug('saveCodArt debug 1');
                //MRigamonti Commentato perché non entrarà mai nell'if - loadRichPrev ritorna sempre false
                //19/09/2014:ABorsani:controllo se la generazione dei codici è stata effettuata
                 boolean isCompleted = true;
                List<Z_Gruppo_offerta__c> listGroup = [SELECT Id,Z_ClienteRegCodArt__c, Z_CodArtReg__c FROM Z_Gruppo_offerta__c WHERE Z_Offerta__c=:prevSisId];
                for(Z_Gruppo_offerta__c grpOff : listGroup){
                    if(grpOff.Z_ClienteRegCodArt__c==null || String.isBlank(grpOff.Z_CodArtReg__c)){
                        isCompleted = false;
                    }
                }

                if(!isCompleted){
                    system.debug('saveCodArt debug 2');
                    if(selCode!=SelOpt.Nessuno.name()){ //E' stato selezionato un codice
                        system.debug('saveCodArt debug 3: selCode ' + selCode);
                        //Recupero i gruppi relativi al codice Bic-Esic selezionato, per determinare il progressivo di partenza
                        List<Z_Gruppo_offerta__c> listGrpOff = [SELECT Id,Z_ClienteRegCodArt__c, Z_CodArtReg__c FROM Z_Gruppo_offerta__c WHERE  Z_CodArtReg__c like :(selCode+'-%') FOR UPDATE];

                        //Recupero i gruppi per la richiesta preventivo attuale, per avere i dati aggiornati
                        Map<Id, Z_Gruppo_offerta__c> mapGrpPrev = reloadGrpOff(true);
                        List<Z_Gruppo_offerta__c> listGrpPrev = mapGrpPrev.values();

                        integer codeLength  = 5;

                        //Determino il valore più alto
                        integer max = 0;

                        String[] listCode;
                        integer prog;

                        Z_Gruppo_offerta__c tmpGrpOff;
                        for(Z_Gruppo_offerta__c grpOff: listGrpOff){
                            system.debug('saveCodArt debug 4');
                            listCode = grpOff.Z_CodArtReg__c.split('-');
                            if(listCode.size()==3){ //Mi assicuro sulla validità del formato

                                try{
                                    prog = integer.valueOf(listCode[2]);
                                }catch(Exception e){
                                    prog = -1;
                                }

                                if(prog>max)
                                    max = prog;
                            }

                        } //for(Z_Gruppo_offerta__c grpOff: listGrpOff)

                        String currProg;
                        integer progLen;
                        String progCode;
                        List<Z_Gruppo_offerta__c> listGrpOffToUpd = new List<Z_Gruppo_offerta__c>();

                        //Scorrimento gruppi offerta con dati aggiornati per valorizzare, dove necessario i codici articolo e il cliente
                        for(Z_Gruppo_offerta__c tmpGrp: listGrpPrev)
                            if(String.isBlank(tmpGrp.Z_CodArtReg__c)){
                                system.debug('saveCodArt debug 5');

                                //Incremento il progressivo
                                max++;

                                currProg = ''+max;
                                progLen = currProg.length();
                                progCode = '';

                                //Imposto degli zeri come prefisso al progressivo
                                progCode =  progLen>codeLength? currProg : (progCode.leftPad(codeLength-progLen).replace(' ','0')+ currProg);

                                    listGrpOffToUpd.add(new Z_Gruppo_offerta__c(Id=tmpGrp.Id, Z_ClienteRegCodArt__c= grpAcc.Z_ClienteRegCodArt__c,
                                                                                Z_CodArtReg__c = (selCode+'-'+progCode)));

                                accOrdId = grpAcc.Z_ClienteRegCodArt__c;
                            }

                        if(!listGrpOffToUpd.isEmpty()){ //Valorizzazione codice articolo registrato da effettuare sui gruppi
                            WithoutSharing_Utilities.updateGruppi(listGrpOffToUpd);


                            //Riestrazione dati aggiornati nelle righe tabella dei gruppi offerta, per mostrare i valori generati
                            mapGrpPrev = reloadGrpOff(false);

                            SystemMessage.MessageConfirm('Salvataggio codice articolo avvenuto con successo');
                        }

                        //Aggiornamento righe tabella dei gruppi offerta con valori aggiornati
                        Z_Gruppo_offerta__c tmpGrp, grpUpdated;
                        for(custGrpOff cgo: custListGrp){

                            tmpGrp = cgo.grp;
                            if(String.isBlank(tmpGrp.Z_CodArtReg__c) && mapGrpPrev.containsKey(tmpGrp.Id)){

                                grpUpdated = mapGrpPrev.get(tmpGrp.Id);
                                tmpGrp.Z_ClienteRegCodArt__c    = grpUpdated.Z_ClienteRegCodArt__c;
                                tmpGrp.Z_CodArtReg__c           = grpUpdated.Z_CodArtReg__c;
                                tmpGrp.Z_ClienteRegCodArt__r    = new Account(Id= grpUpdated.Z_ClienteRegCodArt__c,
                                                                              Name=grpUpdated.Z_ClienteRegCodArt__r.Name);
                            }
                        } //for(custGrpOff cgo


                        stdCtrl.reset();

                        loadRichPrev(false);

                    }
                    else{
                        SystemMessage.MessageWarning('Selezionare un "'+sObjectType.Z_Codice_Cliente_Bic_Esic__c.getLabel()+'" per il cliente selezionato.');
                        saveSuccess = false;
                    }
                } //if(!isCompleted)
            } //if(loadRichPrev(false))

        }catch(Exception e){

            SystemMessage.messageError(e);
            saveSuccess = false;
        }

    }

    public void generaOrdine(){

        system.debug('generaOrdine:: start ');
        saveCodArt();
        if(saveSuccess){

            Savepoint sp;
            boolean isValidRighe = true;

            system.debug('generaOrdine::ord.Z_NumRif__c: '+ord.Z_NumRif__c+' - ord.Z_DataScadenza__c: '+ord.Z_DataScadenza__c);
            if(ord.Z_NumRif__c==null){
                ord.Z_NumRif__c.addError('Specificare un valore');
                isValidRighe = false;
            }

            if(ord.Z_DataScadenza__c==null){
                ord.Z_DataScadenza__c.addError('Specificare un valore');
                isValidRighe = false;
            }

            if(!isValidRighe)
                return;

            try{

                sp = Database.setSavepoint();

                List<Z_RigaOrdineBIC__c> listRighe = new List<Z_RigaOrdineBIC__c>();
                Z_Gruppo_offerta__c grp;
                Z_RigaOrdineBIC__c rigaOrd;

                system.debug('generaOrdine::custListGrp: '+custListGrp);
                Id grpId;
                for(custGrpOff cgo: custListGrp) {
                    system.debug('generaOrdine::custGrpOff cgo: '+cgo);
                    system.debug('generaOrdine::cgo.selected: '+cgo.selected);
                    if(cgo.selected){
                        system.debug('generaOrdine::IN If selected: ');
                        system.debug('generaOrdine::cgo.grp: '+cgo.grp);
                        grp = cgo.grp;

                        //Utilizzato per recuperare il codice cliente BIC eSic
                        system.debug('generaOrdine::grp.Id: '+grp.Id);
                        grpId = grp.Id;

                        system.debug('generaOrdine::grp.Z_QtaArtAcc__c: '+grp.Z_QtaArtAcc__c);
                        if(grp.Z_QtaArtAcc__c==null || grp.Z_QtaArtAcc__c<=0){
                            grp.Z_QtaArtAcc__c.addError('Specificare un valore maggiore di 0');
                            isValidRighe = false;

                            //04/02/2017:ABorsani:aggiunta per verificare gli altri gruppi
                            continue;
                        }

                        system.debug('generaOrdine::ord.Z_Account__c: '+ord.Z_Account__c);
                        if(ord.Z_Account__c==null){
                            ord.Z_Account__c = grp.Z_ClienteRegCodArt__c;
                        }

                        system.debug('generaOrdine::ord.Z_Offerta__c: '+ord.Z_Offerta__c);
                        if(ord.Z_Offerta__c==null)
                            ord.Z_Offerta__c = grp.Z_Offerta__c;

                        if(cgo.grp.Z_GestioneLotti__c){ //articolo speciale

                            system.debug('generaOrdine::grp.Righe_Offerta__r: '+grp.Righe_Offerta__r);
                            for(Z_Rigaofferta__c rigaOff: grp.Righe_Offerta__r){
                                if(rigaOff.Z_Prodotto__r.Z_ArticoloSpeciale__c){

                                    //22/12/2015:ABorsani:aggiunta moltiplicazione qta riga * qta selezionata
                                    rigaOrd = new Z_RigaOrdineBIC__c(Z_Qta__c       = grp.Z_QtaArtAcc__c * rigaOff.Z_Quantity__c,
                                                                    Z_Tipo__c       = 'Speciale',
                                                                    Z_Prodotto__c   = rigaOff.Z_Prodotto__c,
                                                                    Z_GruppOfferta__c= grp.Id
                                                                    );

                                    if(cgo.selLotto=='1'){

                                        rigaOrd.Z_Prezzo__c = rigaOff.Z_PrezzoGGLotto1__c;
                                    }else
                                        if(cgo.selLotto=='2'){
                                            rigaOrd.Z_Prezzo__c = rigaOff.Z_PrezzoGGLotto2__c;
                                    }else
                                        if(cgo.selLotto=='3'){
                                            rigaOrd.Z_Prezzo__c = rigaOff.Z_PrezzoGGLotto3__c;
                                    }else{

                                        cgo.grp.Z_QtaArtAcc__c.addError('Selezionare il prezzo');
                                        isValidRighe = false;
                                    }
                                    listRighe.add(rigaOrd);

                                    if(rigaOff.Z_Prodotto__c==null){
                                        cgo.grp.Z_QtaArtAcc__c.addError('Articolo non presente sul gruppo');
                                        isValidRighe = false;
                                    }
                                }
                            }


                        }else{

                            if(grp.Z_ArtAccess__c==null){
                                cgo.grp.Z_QtaArtAcc__c.addError(Z_gruppo_Offerta__c.Z_ArtAccess__c.getDescribe().getLabel()+
                                                                     ' non presente sul gruppo');
                                isValidRighe = false;
                            }

                            //Articolo Accessoriato
                            listRighe.add(new Z_RigaOrdineBIC__c(Z_Qta__c       = grp.Z_QtaArtAcc__c,
                                                            Z_Tipo__c       = 'Accessoriato',
                                                            Z_Prodotto__c   = grp.Z_ArtAccess__c,
                                                            Z_GruppOfferta__c= grp.Id,
                                                            Z_Prezzo__c     = grp.Z_Totale_GG_Commerciale__c,
                                                            Z_isParentProd__c  = true
                                                            ));

                            //Generazione una riga d'ordine per ogni articolo del gruppo
                            for(Z_Rigaofferta__c rigaOff: grp.Righe_Offerta__r){

                                if(grp.Z_QtaArtAcc__c!=null){
                                    //22/12/2015:ABorsani:aggiunta moltiplicazione qta riga * qta selezionata
                                    rigaOrd = new Z_RigaOrdineBIC__c(Z_Qta__c       = grp.Z_QtaArtAcc__c * rigaOff.Z_Quantity__c,
                                                                    Z_Tipo__c       = 'Accessoriato',
                                                                    Z_Prodotto__c   = rigaOff.Z_Prodotto__c,
                                                                    Z_Prezzo__c     = rigaOff.Z_Prezzo_GG_Commerciale__c,
                                                                    Z_GruppOfferta__c= grp.Id);

                                    listRighe.add(rigaOrd);
                                }

                                if(rigaOff.Z_Prodotto__c==null){
                                    cgo.grp.Z_QtaArtAcc__c.addError('Articolo non presente sul gruppo');
                                    isValidRighe = false;
                                }
                            } //for(Z_Rigaofferta__c rigaOff:

                        }
                    }//if(cgo.selected)

                    system.debug('generaOrdine::END if(cgo.selected): ');
                }

                if(isValidRighe){

                    if(!listRighe.isEmpty()){

                        //Estrazione codice cliente Bic-eSic
                        Z_Gruppo_offerta__c grpOff = [select id, Z_CodArtReg__c
                                                      from Z_Gruppo_Offerta__c
                                                      where id=:grpId];

                        if(grpOff.Z_CodArtReg__c!=null){
                            String[] codiceBE = grpOff.Z_CodArtReg__c.split('-');
                            if(codiceBE.size()>=2)
                                ord.Z_CodCliEsic__c = codiceBE[0]+'-'+codiceBE[1];
                            else
                                ord.Z_CodCliEsic__c = codiceBE[0];

                            ord.Z_DataInvio__c = Datetime.Now();
                            ord.Z_FTCOrdine__c = UserInfo.getUserId();
                            insert ord;


                            for(Z_RigaOrdineBIC__c ro: listRighe)
                                //ro.Z_Order__c = ord.Id;
                                ro.Z_OrdineBic__c = ord.Id;

                            insert listRighe;

                            //02/02/2017:ABorsani: spostata perchè da eseguire solo dal pulsante "Salva e invia ordine", ovvero
                            //                      quando lo stato è "Ordine Acquisito" o "Approvata"
                            //if(richPrev.Z_Stato__c!=Cost.RP_STAGE_ORDACQ)
                            //  RichiestaPrev_Utilities.impostaStatoOrdineAcquisito(richPrev.Id);

                            SystemMessage.messageConfirm('Generazione ordine avvenuta con successo');

                            ord = new Z_OrdineBIC__c();

                        }else
                            SystemMessage.messageWarning('Registrare il codice articolo prima di generare l\'ordine');

                    } else
                        SystemMessage.messageWarning('Selezionare almeno un gruppo per generare l\'ordine');
                }

            }catch(Exception e){

                database.rollback(sp);
                SystemMessage.messageError(e);
                ord = ord.clone(false,false);
            }
        }

    }
    public class custGrpOff{
        public boolean selected             {get; set;}
        public boolean isSent               {get; set;}
        public Z_Gruppo_offerta__c  grp     {get; set;}
        public List<SelectOption> listSO    {get; set;}
        public String   selLotto            {get; set;}

        public custGrpOff(Z_Gruppo_offerta__c   grpOff){

            this.grp = grpOff;
            if(grp.Z_GestioneLotti__c){

                listSO = new List<SelectOption>();
                for(Z_Rigaofferta__c rigaOff: grp.Righe_Offerta__r){
                    if(rigaOff.Z_Prodotto__r.Z_ArticoloSpeciale__c){
                        if(rigaOff.Z_PrezzoGGLotto1__c!=null){
                            listSO.add(new SelectOption('1',rigaOff.CurrencyIsoCode+' '+StringUtilities.formatDecimali(4,(double)rigaOff.Z_PrezzoGGLotto1__c)));
                        }
                        if(rigaOff.Z_PrezzoGGLotto2__c!=null){
                            listSO.add(new SelectOption('2',rigaOff.CurrencyIsoCode+' '+StringUtilities.formatDecimali(4,(double)rigaOff.Z_PrezzoGGLotto2__c)));
                        }
                        if(rigaOff.Z_PrezzoGGLotto3__c!=null){
                            listSO.add(new SelectOption('3',rigaOff.CurrencyIsoCode+' '+StringUtilities.formatDecimali(4,(double)rigaOff.Z_PrezzoGGLotto3__c)));
                        }
                        listSO.add(0,new SelectOption('-1','--Nessuno--'));
                        break;
                    }
                }
            }

        }
    }

}