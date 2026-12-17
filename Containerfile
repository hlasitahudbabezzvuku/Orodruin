FROM quay.io/fedora/fedora-bootc:rawhide AS common

COPY scripts/common.sh /tmp/common.sh
RUN /tmp/common.sh && rm /tmp/common.sh

FROM common AS anar

FROM common AS isil
