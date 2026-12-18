FROM quay.io/fedora/fedora-bootc:rawhide AS common

COPY overlay/ /

COPY scripts/common.sh /tmp/common.sh
RUN /tmp/common.sh && rm /tmp/common.sh

FROM common AS anar

COPY scripts/anar.sh /tmp/anar.sh
RUN /tmp/anar.sh && rm /tmp/anar.sh

FROM common AS isil

COPY scripts/isil.sh /tmp/isil.sh
RUN /tmp/isil.sh && rm /tmp/isil.sh
