import { LightningElement, track } from 'lwc';
import getOpportunitiesServer from '@salesforce/apex/OpportunityReportPageController.getOpportunitiesServer';
import getStagePicklistValues from '@salesforce/apex/OpportunityReportPageController.getStagePicklistValues';
import deleteOpportunity from '@salesforce/apex/OpportunityReportPageController.deleteOpportunity';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const ACTIONS = [
    { label: 'Edit', name: 'edit' },
    { label: 'Delete', name: 'delete' }
];

export default class OpportunityReport extends NavigationMixin(LightningElement) {
    @track opportunities = [];
    budgetYear = new Date().getFullYear().toString();
    stageName = 'all';
    closeDate = '';
    showSpinner = false;
    stageOptions = [];
    sortedBy = 'Name';
    sortedDirection = 'asc';

    columns = [
        { label: 'Name', fieldName: 'Name', sortable: true },
        { label: 'Fiscal Year', fieldName: 'FiscalYear', sortable: true },
        { label: 'Amount', fieldName: 'Amount', type: 'currency', sortable: true },
        { label: 'Stage', fieldName: 'StageName', sortable: true },
        { label: 'Description', fieldName: 'Description' },
        { label: 'Close Date', fieldName: 'CloseDate', type: 'date', sortable: true },
        { label: 'Size', fieldName: 'Size__c', sortable: true },
        { type: 'action', typeAttributes: { rowActions: ACTIONS } }
    ];

    get yearOptions() {
        const currentYear = new Date().getFullYear();
        const options = [{ label: 'All Years', value: 'all' }];
        for (let i = -2; i <= 2; i++) {
            const year = (currentYear + i).toString();
            options.push({ label: year, value: year });
        }
        return options;
    }

    get totalAmount() {
        return this.opportunities.reduce((sum, opp) => sum + (opp.Amount || 0), 0);
    }

    get formattedTotalAmount() {
        return new Intl.NumberFormat('en-US', {
            style: 'currency',
            currency: 'USD'
        }).format(this.totalAmount);
    }

    get hasOpportunities() {
        return this.opportunities.length > 0;
    }

    connectedCallback() {
        this.loadStageOptions();
        this.doInit();
    }

    async loadStageOptions() {
        try {
            this.stageOptions = await getStagePicklistValues();
        } catch (e) {
            console.error(e);
        }
    }

    handleYearChange(event) {
        this.budgetYear = event.detail.value;
        this.doInit();
    }

    handleStageChange(event) {
        this.stageName = event.detail.value;
        this.doInit();
    }

    handleCloseDateChange(event) {
        this.closeDate = event.detail.value || '';
        this.doInit();
    }

    handleSort(event) {
        this.sortedBy = event.detail.fieldName;
        this.sortedDirection = event.detail.sortDirection;
        this.sortData();
    }

    sortData() {
        const data = [...this.opportunities];
        const field = this.sortedBy;
        const direction = this.sortedDirection === 'asc' ? 1 : -1;

        data.sort((a, b) => {
            const valA = a[field] == null ? '' : a[field];
            const valB = b[field] == null ? '' : b[field];
            if (typeof valA === 'string') {
                return direction * valA.localeCompare(valB);
            }
            return direction * (valA - valB);
        });

        this.opportunities = data;
    }

    handleRowAction(event) {
        const action = event.detail.action;
        const row = event.detail.row;

        if (action.name === 'edit') {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: row.Id,
                    objectApiName: 'Opportunity',
                    actionName: 'edit'
                }
            });
        } else if (action.name === 'delete') {
            this.handleDelete(row.Id);
        }
    }

    async handleDelete(recordId) {
        try {
            this.showSpinner = true;
            await deleteOpportunity({ opportunityId: recordId });
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Opportunity deleted',
                    variant: 'success'
                })
            );
            await this.doInit();
        } catch (e) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: e.body?.message || 'Failed to delete',
                    variant: 'error'
                })
            );
            this.showSpinner = false;
        }
    }

    handleExportCSV() {
        if (!this.opportunities.length) return;

        const headers = ['Name', 'Fiscal Year', 'Amount', 'Stage', 'Description', 'Close Date', 'Size'];
        const fields = ['Name', 'FiscalYear', 'Amount', 'StageName', 'Description', 'CloseDate', 'Size__c'];

        let csv = headers.join(',') + '\n';
        this.opportunities.forEach(opp => {
            const row = fields.map(field => {
                let val = opp[field] != null ? String(opp[field]) : '';
                if (val.includes(',') || val.includes('"') || val.includes('\n')) {
                    val = '"' + val.replace(/"/g, '""') + '"';
                }
                return val;
            });
            csv += row.join(',') + '\n';
        });

        const hiddenElement = document.createElement('a');
        hiddenElement.href = 'data:text/csv;charset=utf-8,' + encodeURIComponent('\uFEFF' + csv);
        hiddenElement.download = 'opportunity_report.csv';
        hiddenElement.target = '_blank';
        document.body.appendChild(hiddenElement);
        hiddenElement.click();
        document.body.removeChild(hiddenElement);
    }

    async doInit() {
        try {
            this.showSpinner = true;
            const params = {
                budgetYear: this.budgetYear,
                stageName: this.stageName,
                closeDate: this.closeDate
            };
            this.opportunities = await getOpportunitiesServer({ params });
            this.sortData();
        } catch (e) {
            console.error(e);
        } finally {
            this.showSpinner = false;
        }
    }
}
