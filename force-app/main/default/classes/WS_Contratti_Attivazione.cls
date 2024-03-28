/**
*   Autore:         Andrea Borsani
*   Data creazione: 27/05/2014
*   Descrizione:    Conferma un contratto in stato Bozza dal portale eCommerce
*
**/
global class WS_Contratti_Attivazione {

    webService static Response insertContratto(InputContratto inputContr) {

        Error err = new Error();
        DatiContratto datiContr = new DatiContratto();
        Response res = new Response(err, datiContr);
        Savepoint sp;
        try {
            System.debug('$$$ inputContr ' + inputContr);
            System.debug('§§§err first: ' + err);
            if (inputContr == null || String.isBlank(inputContr.idContrattoSF)) {
                err.setMsg('8', 'Dati obbligatori');
            } else {

                Contract contr = recuperaContratto(inputContr.idContrattoSF, err);
                System.debug('§§§err: ' + err);
                if (contr == null || err.code != null) {
                    return res;
                }

                // R. Scarcali 20151216 - Modificata la gestione dello stato del contratto                  
                sp = Database.setSavepoint();

                // R. Scarcali 20160115 - Verifico se ci sono degli ODS
                List<Z_OrdineServizio__c> lOdS = [
                        SELECT Id
                                FROM Z_OrdineServizio__c
                                WHERE Z_Contratto__c = :contr.Id
                                        AND
                                        Stato__c = :Cost.ODS_PREVENTIVATO
                                        AND
                                        (Z_Metodo_Pagamento__c IN :Util.getMetodiPagamento_eCommerce() )
                ];

                if (lOdS.size() == 1) {
                    lOdS.get(0).Z_Richiesta_Fatturazione__c = true;
                    update lOdS;
                } else if (lOdS.size() > 1) {
                    contr.Z_Alert_Fatturazione__c = true;
                }
                // FINE - R. Scarcali 20160115  - Verifico se ci sono degli ods

                contr.Status = Cost.CONTRACT_STATUS_ATTIVATO;
                update contr;

                System.debug('$$$ heap size ' + Limits.getHeapSize());

                List<Z_CodiciContratto__c> listCodContratto = [SELECT Id FROM Z_CodiciContratto__c WHERE Z_Contratto__c = :contr.Id];
                Id codContratto;
                if(!listCodContratto.isEmpty() && listCodContratto.size() == 1){
                    codContratto = listCodContratto[0].Id;
                }

                //*********************
                // EScudo 05/01/17, generating PDF from VF
                system.debug('PDF gen info: '+contr.Id+' '+codContratto);
                PageReference pdfPage = new PageReference('/apex/PrintContractPdf?contrId=' + contr.Id + '&codContrattoId=' + codContratto);
                Blob pdfBlob;

                if (!Test.isRunningTest()) {
                    pdfBlob = pdfPage.getContentAsPDF();
                    System.debug('Blob file ' + pdfBlob);
                } else {
                    String myString = 'test';
                    pdfBlob = Blob.valueOf(myString);
                }
                //*********************

                //Inserimento allegato
                //if(String.isNotBlank(inputContr.contenutoFile))
                Attachment att = new Attachment(ParentId = contr.Id, Name = contr.Name, Body = pdfBlob);
                insert att;

                File doc = new File();
                doc.BodyLength = att.Body.size();
                doc.Body = att.Body;
                System.debug('§§§att.id:' + att.Id);
                System.debug('§§§doc.BodyLength:' + doc.BodyLength);
                System.debug('§§§doc.Body:' + EncodingUtil.base64Encode(pdfBlob));
                datiContr.idContrattoSF = contr.Id;
                datiContr.numeroContratto = contr.ContractNumber;
                datiContr.serialNumberContratto = contr.Name;
                datiContr.allegato = doc;
                err.setMsg('0', Cost.WS_Valid_Code);
                System.debug('§§§Return:' + datiContr);
            }

        } catch (Exception e) {
            System.debug('$$$ exception ' + e);
            err.setMsg('-1', Cost.WS_Error_DB + ': ' + e);

            if (sp != null) {
                Database.rollback(sp);
            }
        }

        return res;
    }

    //Verifica la validità del contratto
    static Contract recuperaContratto(String impId, Error err) {

        Contract contr;
        List<Contract> listContr = [
                SELECT Id,Status, ContractNumber, Name, Z_Codice_Prodotto__c, Z_Codice_Prodotto__r.ProductCode, Z_Prodotto__c, (SELECT Id, Z_TipoServizio__c, Z_TipoContratto__c FROM Codice_Contratto__r)
                        FROM Contract
                        WHERE Id = :impId
        ];
        if (listContr.isEmpty()) {
            err.setMsg('1', 'Contratto non trovato');
        } else {
            contr = listContr[0];
            System.debug('°°°°°contr: ' + contr);

            if (contr.Status != 'Bozza') {
                err.setMsg('6', 'Stato contratto non valido: ' + listContr[0].Status);
            }

//EScudo, 21/01/2019: il codice contratto viene ora legato al contratto dopo l'attivazione, cerco quindi il codice a sistema, per nome (nome contratto = nome codice per sito attivazioni)
/*	
            if(contr.Codice_Contratto__r.isEmpty())
                err.setMsg('4', 'Codice contratto non a sistema');
            else{
                string tipoServizio = '';
                string tipoContratto = '';
                string codiceProdotto = '';
                if(contr.Codice_Contratto__r[0].Z_TipoServizio__c != null){
                    tipoServizio = contr.Codice_Contratto__r[0].Z_TipoServizio__c;
                }
                if(contr.Codice_Contratto__r[0].Z_TipoContratto__c != null){
                    tipoContratto = contr.Codice_Contratto__r[0].Z_TipoContratto__c;
                }
                if(contr.Z_Codice_Prodotto__c != null && contr.Z_Codice_Prodotto__r.productCode != null)
                    codiceProdotto = contr.Z_Codice_Prodotto__r.productCode;
*/
            String tipoServizio = '';
            String tipoContratto = '';
            String codiceProdotto = '';
            List<Z_CodiciContratto__c> codiceContrList = [
                    SELECT Id, Name, Z_TipoServizio__c, Z_TipoContratto__c
                            FROM Z_CodiciContratto__c
                            WHERE Z_Codice__c = :contr.Name OR Z_CodiceCodif__c =:contr.Name
            ];
            if (codiceContrList.isEmpty()) {
                err.setMsg('4', 'Codice contratto non a sistema');
            } else {
                Z_CodiciContratto__c codiceContr = codiceContrList[0];

                if (codiceContr.Z_TipoServizio__c != null) {
                    tipoServizio = codiceContr.Z_TipoServizio__c;
                }
                if (codiceContr.Z_TipoContratto__c != null) {
                    tipoContratto = codiceContr.Z_TipoContratto__c;
                }
                if (contr.Z_Codice_Prodotto__c != null && contr.Z_Codice_Prodotto__r.ProductCode != null) {
                    codiceProdotto = contr.Z_Codice_Prodotto__r.ProductCode;
                }

                System.debug('§§§codiceProdotto: ' + codiceProdotto);
                System.debug('§§§tipoContratto: ' + tipoContratto);
                System.debug('§§§tipoServizio: ' + tipoServizio);

                if (!String.isEmpty(tipoServizio) && !String.isEmpty(tipoContratto)) {
                    List<Info_Contratto_PDF__mdt> infoContrattoList = [
                            SELECT Id, DeveloperName, Z_Condizioni__c, Z_Footer__c, Z_Header__c,
                                    Z_TestoFInale__c, Z_Titolo__c
                                    FROM Info_Contratto_PDF__mdt
                                    WHERE Z_TipoServizio__c = :tipoServizio
                                            AND Z_TipoContratto__c = :tipoContratto
                                            AND (Z_CodProdotto__c = :codiceProdotto
                                                    OR Z_CodProdotto__c = '')
                    ];
                    if (infoContrattoList.isEmpty()) {
                        err.setMsg('4', 'Impostazioni contratto non trovate');
                        System.debug('WS_Contratti_Attivazione::recuperaContratto:: no record found in Info_Contratto_PDF__mdt table, check values');
                    }
                }
            }
        }

        return contr;
    }

    global class InputContratto {

        webService String idContrattoSF;        //Id SF contratto
        //webService String statoContratto;
        //webService String nomeFile;
        //webService String contenutoFile;
    }

    global class Error {

        webService String code;
        webService String description;

        public void setMsg(String code, String description) {

            this.code = code;
            this.description = description;
        }
    }

    global class DatiContratto {

        webService String idContrattoSF;        //Id SF contratto
        webService String numeroContratto;      //Numero contratto
        webService String serialNumberContratto;//Name
        webService File allegato;               //allegato PDF
    }

    global class File {

        webService Integer BodyLength;
        webService Blob Body;
    }

    global class Response {

        webService Error err;
        webService DatiContratto contratto;

        public Response(Error err, DatiContratto contratto) {

            this.err = err;
            this.contratto = contratto;
        }

    }
}