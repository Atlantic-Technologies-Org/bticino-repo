import { LightningElement, api } from 'lwc';

export default class Clc_selectedAccount extends LightningElement {
    @api input_previewAccountStructure;

    @api get inputElements() {
        return this.template.querySelectorAll('lightning-input');
    }
}