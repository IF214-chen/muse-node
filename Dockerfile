FROM ghcr.io/xtls/xray-core:latest AS xray
FROM alpine:3.22
RUN apk add --no-cache nginx
COPY --from=xray /usr/local/bin/xray /usr/local/bin/xray
COPY --from=xray /usr/local/share/xray/ /usr/local/share/xray/
ENV XRAY_LOCATION_ASSET=/usr/local/share/xray
COPY entrypoint.sh /entrypoint.sh
COPY nginx.conf.template /etc/nginx/nginx.conf.template
RUN chmod +x /entrypoint.sh && mkdir -p /var/log/nginx /var/lib/nginx /run/nginx
EXPOSE 10000
CMD ["/entrypoint.sh"]
